import 'package:alma_desktop/core/widgets/deal_dialog.dart';
import 'dart:async';
import 'dart:io';

import 'package:alma_desktop/core/config/app_config.dart';
import 'package:alma_desktop/core/services/file_picker_service/file_picker_service.dart';
import 'package:alma_desktop/core/errors/app_messages.dart';
import 'package:alma_desktop/core/services/desktop_notification_service.dart';
import 'package:alma_desktop/core/services/reverb_service/reverb_service.dart';
import 'package:alma_desktop/core/services/reverb_service/inbox_visibility_change.dart';
import 'package:alma_desktop/features/auth/domain/entities/user.dart';
import 'package:alma_desktop/features/global/presentation/controllers/global_controller.dart';
import 'package:alma_desktop/features/main/data/models/deal_last_message_model.dart';
import 'package:alma_desktop/features/main/data/models/deal_model.dart';
import 'package:alma_desktop/features/main/domain/entities/deal.dart';
import 'package:alma_desktop/features/main/domain/entities/company_location.dart';
import 'package:alma_desktop/features/main/domain/entities/crm_session.dart';
import 'package:alma_desktop/features/main/domain/entities/deal_message.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_deal_messages_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_lost_deals_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_open_deals_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_won_deals_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_deals_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/get_company_locations_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/send_message_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/update_message_use_case.dart';
import 'package:alma_desktop/features/main/domain/usecases/delete_message_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:alma_desktop/core/errors/failures.dart';

class ChatController extends GetxController {
  ChatController({
    required this.getOpenDealsUseCase,
    required this.getWonDealsUseCase,
    required this.getLostDealsUseCase,
    required this.getDealMessagesUseCase,
    required this.sendMessageUseCase,
    required this.updateMessageUseCase,
    required this.deleteMessageUseCase,
    required this.getCompanyLocationsUseCase,
    required this.notificationService,
  });

  final GetOpenDealsUseCase getOpenDealsUseCase;
  final GetWonDealsUseCase getWonDealsUseCase;
  final GetLostDealsUseCase getLostDealsUseCase;
  final GetDealMessagesUseCase getDealMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final UpdateMessageUseCase updateMessageUseCase;
  final DeleteMessageUseCase deleteMessageUseCase;
  final GetCompanyLocationsUseCase getCompanyLocationsUseCase;
  final DesktopNotificationService notificationService;
  final FilePickerService _filePickerService = FilePickerService();

  final TextEditingController messageController = TextEditingController();
  final ScrollController messagesScrollController = ScrollController();

  static const int _messagesPerPage = 40;
  static const int _dealsPerPage = 30;
  static const Duration _dealsCacheTtl = Duration(seconds: 20);

  bool isLoadingDeals = true;
  bool isLoadingMessages = false;
  bool isLoadingOlderMessages = false;
  bool isSendingMessage = false;
  bool isRefreshing = false;
  bool isLoadingMoreDeals = false;
  bool hasOlderMessages = false;
  bool showEmojiPicker = false;
  bool isUpdatingMessage = false;
  int? deletingMessageId;
  bool isLoadingCompanyLocations = false;
  String? companyLocationsErrorMessage;

  List<Deal> allDeals = const [];
  List<Deal> filteredDeals = const [];
  List<DealMessage> messages = const [];
  List<CompanyLocation> companyLocations = const [];

  String searchQuery = '';
  bool attentionOnly = false;
  Deal? selectedDeal;
  DealMessage? editingMessage;
  final Map<int, String> _draftText = {};
  final Map<int, List<File>> _draftAttachments = {};
  final Map<int, DealMessage> _draftEdits = {};
  bool _restoringDraft = false;
  List<File> selectedAttachments = const [];
  String? dealsErrorMessage;
  String? messagesErrorMessage;
  DateTime? _lastDealsLoadedAt;
  int _openDealsPage = 1;
  bool _hasMoreOpenDeals = false;
  int _messagesRequestId = 0;
  int _visibilityRevision = 0;
  final Set<int> _revokedDeals = {};
  int _currentMessagesPage = 1;
  ReverbService? _reverbService;
  bool _isReverbConnected = false;
  final List<String> _subscribedChannelNames = <String>[];
  final Map<int, int> _unreadCountByDealId = <int, int>{};
  final Set<int> _newDealIds = <int>{};
  final Set<String> _seenIncomingMessages = <String>{};
  int? _subscribedDealId;

  final Map<String, List<DealMessage>> _messagesCache =
      <String, List<DealMessage>>{};
  final Map<String, int> _messagesPageCache = <String, int>{};
  final Map<String, bool> _hasOlderCache = <String, bool>{};

  bool showContactDealHistory = false;
  String? _fullHistoryAnchorPhone;

  bool get isReverbConnected => _isReverbConnected;
  int unreadCountForDeal(int dealId) => _unreadCountByDealId[dealId] ?? 0;
  bool hasUnreadForDeal(int dealId) => unreadCountForDeal(dealId) > 0;
  bool isNewDeal(int dealId) => _newDealIds.contains(dealId);
  int get attentionDealCount => allDeals
      .where((deal) => isNewDeal(deal.id) || hasUnreadForDeal(deal.id))
      .length;

  void setAttentionOnly(bool value) {
    attentionOnly = value;
    _applySearch();
    update();
  }

  String _messageCacheKey(int dealId) =>
      showContactDealHistory ? '${dealId}_full' : '${dealId}_std';

  @override
  void onInit() {
    super.onInit();
    messagesScrollController.addListener(_onMessagesScroll);
    messageController.addListener(_rememberDraft);
    loadDeals().then((_) => initializeReverb());
  }

  @override
  void onClose() {
    if (_reverbService != null) {
      for (final name in _subscribedChannelNames) {
        _reverbService!.unsubscribeFromChannel(name);
      }
      _subscribedChannelNames.clear();
    }
    _reverbService?.dispose();
    messagesScrollController.removeListener(_onMessagesScroll);
    messageController.removeListener(_rememberDraft);
    messageController.dispose();
    messagesScrollController.dispose();
    super.onClose();
  }

  Future<void> loadDeals({bool refresh = false}) async {
    if (!refresh &&
        _lastDealsLoadedAt != null &&
        DateTime.now().difference(_lastDealsLoadedAt!) < _dealsCacheTtl &&
        allDeals.isNotEmpty) {
      return;
    }

    if (refresh) {
      isRefreshing = true;
    } else {
      isLoadingDeals = true;
    }
    dealsErrorMessage = null;
    update();

    final params = const GetDealsParams(page: 1, perPage: _dealsPerPage);
    final revision = _visibilityRevision;
    final result = await getOpenDealsUseCase(params);
    if (revision != _visibilityRevision) return;

    final loadedDeals = <Deal>[];
    String? firstFailure;

    result.fold(
      (failure) {
        firstFailure = failure.message ?? 'failed_to_load_open_deals'.tr;
        _openDealsPage = 1;
        _hasMoreOpenDeals = false;
      },
      (paginator) {
        loadedDeals.addAll(paginator.data);
        _openDealsPage = paginator.currentPage;
        _hasMoreOpenDeals = paginator.hasMorePages;
      },
    );

    final deduplicated = _deduplicateDeals(loadedDeals);
    deduplicated.sort((a, b) {
      final aTs = _dealOrderingTimestamp(a);
      final bTs = _dealOrderingTimestamp(b);
      return bTs.compareTo(aTs);
    });

    _revokedDeals.removeAll(deduplicated.map((deal) => deal.id));
    allDeals = deduplicated;
    _lastDealsLoadedAt = DateTime.now();

    // Selection is independent of the active inbox: archived conversations can
    // still be viewed, but must never be inserted back into the open queue.
    final selected = allDeals.where((deal) => deal.id == selectedDeal?.id);
    if (selected.isNotEmpty) selectedDeal = selected.first;

    _applySearch();

    if (selectedDeal == null && filteredDeals.isNotEmpty) {
      await selectDeal(filteredDeals.first, silentLoading: true);
    }

    dealsErrorMessage = firstFailure;
    isLoadingDeals = false;
    isRefreshing = false;
    update();

    if (firstFailure != null) {
      AppMessages.showSnackBar(
        type: ErrorType.error,
        title: 'error'.tr,
        message: firstFailure,
      );
    }
  }

  Future<void> refreshAll() async {
    await loadDeals(refresh: true);
    if (selectedDeal != null) {
      await loadMessagesForSelectedDeal(refresh: true, showLoader: false);
    }
  }

  bool get hasMoreDeals => _hasMoreOpenDeals;

  Future<void> loadMoreDeals() async {
    if (isLoadingDeals || isRefreshing || isLoadingMoreDeals || !hasMoreDeals) {
      return;
    }

    isLoadingMoreDeals = true;
    update();

    final loadedDeals = <Deal>[];
    String? firstFailure;

    final revision = _visibilityRevision;
    if (_hasMoreOpenDeals) {
      final nextPage = _openDealsPage + 1;
      final result = await getOpenDealsUseCase(
        GetDealsParams(page: nextPage, perPage: _dealsPerPage),
      );
      if (revision != _visibilityRevision) return;
      result.fold(
        (failure) {
          firstFailure = failure.message ?? 'failed_to_load_open_deals'.tr;
        },
        (paginator) {
          loadedDeals.addAll(paginator.data);
          _openDealsPage = paginator.currentPage;
          _hasMoreOpenDeals =
              paginator.hasMorePages &&
              paginator.currentPage > nextPage - 1 &&
              paginator.data.isNotEmpty;
        },
      );
    }

    _revokedDeals.removeAll(loadedDeals.map((deal) => deal.id));
    if (loadedDeals.isNotEmpty) {
      final merged = _deduplicateDeals([...allDeals, ...loadedDeals]);
      merged.sort((a, b) {
        final aTs = _dealOrderingTimestamp(a);
        final bTs = _dealOrderingTimestamp(b);
        return bTs.compareTo(aTs);
      });
      allDeals = merged;
      _applySearch();
    }

    isLoadingMoreDeals = false;
    update();

    if (firstFailure != null) {
      AppMessages.showSnackBar(
        type: ErrorType.error,
        title: 'error'.tr,
        message: firstFailure,
      );
    }
  }

  void onSearchChanged(String value) {
    searchQuery = value.trim();
    _applySearch();
    update();
  }

  void toggleEmojiPicker() {
    showEmojiPicker = !showEmojiPicker;
    update();
  }

  void hideEmojiPicker() {
    if (!showEmojiPicker) return;
    showEmojiPicker = false;
    update();
  }

  void addEmoji(String emoji) {
    final text = messageController.text;
    final selection = messageController.selection;
    final start = selection.start >= 0 ? selection.start : text.length;
    final end = selection.end >= 0 ? selection.end : text.length;
    final nextText = text.replaceRange(start, end, emoji);
    messageController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
    update();
  }

  Future<void> pickMediaAttachment() async {
    final picked = await _filePickerService.pickMultipleMedia();
    if (picked == null || picked.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.info,
        title: 'info'.tr,
        message: 'no_file_selected'.tr,
      );
      return;
    }
    _setSelectedAttachments(picked);
    hideEmojiPicker();
    update();
  }

  Future<void> pickDocumentAttachment() async {
    final picked = await _filePickerService.pickMultipleFiles();
    if (picked == null || picked.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.info,
        title: 'info'.tr,
        message: 'no_file_selected'.tr,
      );
      return;
    }
    _setSelectedAttachments(picked);
    hideEmojiPicker();
    update();
  }

  Future<void> pickImageAttachment() async {
    final picked = await _filePickerService.pickMultipleImages();
    if (picked == null || picked.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.info,
        title: 'info'.tr,
        message: 'no_image_selected'.tr,
      );
      return;
    }
    _setSelectedAttachments(picked);
    hideEmojiPicker();
    update();
  }

  Future<void> pickImageFromClipboard() async {
    Uint8List? imageBytes;
    try {
      imageBytes = await Pasteboard.image;
    } catch (_) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'error'.tr,
        message: 'clipboard_image_read_failed'.tr,
      );
      return;
    }

    if (imageBytes == null || imageBytes.isEmpty) {
      return;
    }

    try {
      final tempPath =
          '${Directory.systemTemp.path}${Platform.pathSeparator}alma_clip_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(tempPath);
      await file.writeAsBytes(imageBytes, flush: true);
      if (!_validateAttachment(file)) return;
      _setSelectedAttachments([...selectedAttachments, file]);
      hideEmojiPicker();
      update();
    } catch (_) {
      AppMessages.showSnackBar(
        type: ErrorType.error,
        title: 'error'.tr,
        message: 'clipboard_image_prepare_failed'.tr,
      );
    }
  }

  Future<void> pasteFromClipboard() async {
    final dealId = selectedDeal?.id;
    if (dealId == null || isSendingMessage || isUpdatingMessage) return;
    final value = messageController.value;
    if (editingMessage == null) {
      try {
        final paths = await Pasteboard.files();
        final files = <File>[];
        for (final path in paths) {
          final file = File(path);
          if (await file.exists()) files.add(file);
        }
        if (selectedDeal?.id != dealId || isClosed) return;
        if (files.isNotEmpty) {
          _setSelectedAttachments([...selectedAttachments, ...files]);
          update();
          return;
        }
        final bytes = await Pasteboard.image;
        if (selectedDeal?.id != dealId || isClosed) return;
        if (bytes != null && bytes.isNotEmpty) {
          final file = File(
            '${Directory.systemTemp.path}/alma_clip_${DateTime.now().microsecondsSinceEpoch}.png',
          );
          await file.writeAsBytes(bytes, flush: true);
          if (selectedDeal?.id != dealId || isClosed) {
            await file.delete();
            return;
          }
          _setSelectedAttachments([...selectedAttachments, file]);
          update();
          return;
        }
      } catch (_) {
        // Native clipboard formats may be unavailable; plain text still works.
      }
    }
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (selectedDeal?.id != dealId ||
        isClosed ||
        messageController.value != value) {
      return;
    }
    final text = data?.text;
    if (text == null || text.isEmpty) return;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    messageController.value = TextEditingValue(
      text: value.text.replaceRange(start, end, text),
      selection: TextSelection.collapsed(offset: start + text.length),
    );
  }

  Future<void> pickVideoAttachment() async {
    final picked = await _filePickerService.pickMultipleVideos();
    if (picked == null || picked.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.info,
        title: 'info'.tr,
        message: 'no_video_selected'.tr,
      );
      return;
    }
    _setSelectedAttachments(picked);
    hideEmojiPicker();
    update();
  }

  Future<void> pickAudioAttachment() async {
    final picked = await _filePickerService.pickMultipleAudio();
    if (picked == null || picked.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.info,
        title: 'info'.tr,
        message: 'no_audio_selected'.tr,
      );
      return;
    }
    _setSelectedAttachments(picked);
    hideEmojiPicker();
    update();
  }

  void clearAttachment() {
    selectedAttachments = const [];
    _rememberDraft();
    update();
  }

  void removeAttachmentAt(int index) {
    if (index < 0 || index >= selectedAttachments.length) return;
    final next = List<File>.from(selectedAttachments)..removeAt(index);
    selectedAttachments = next;
    _rememberDraft();
    update();
  }

  void _setSelectedAttachments(List<File> files) {
    final valid = <File>[];
    for (final file in files) {
      if (_validateAttachment(file)) {
        valid.add(file);
      }
    }
    selectedAttachments = {
      for (final file in valid) file.path: file,
    }.values.toList();
    _rememberDraft();
  }

  bool isImageAttachment(File file) {
    return _filePickerService.isImageFile(file);
  }

  String _attachmentTypeFor(File file) {
    if (_filePickerService.isImageFile(file)) return 'imageMessage';
    if (_filePickerService.isVideoFile(file)) return 'videoMessage';
    final extension = _filePickerService.getFileExtension(file);
    if (['mp3', 'wav', 'flac', 'aac', 'ogg', 'm4a'].contains(extension)) {
      return 'audioMessage';
    }
    return 'documentMessage';
  }

  bool _validateAttachment(File file) {
    final sizeBytes = file.lengthSync();
    const maxBytes = 10 * 1024 * 1024; // 10MB from backend rule
    if (sizeBytes > maxBytes) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'error'.tr,
        message: 'attachment_too_large'.tr,
      );
      return false;
    }
    return true;
  }

  Future<void> selectDeal(Deal deal, {bool silentLoading = false}) async {
    if (_revokedDeals.contains(deal.id)) return;
    if (selectedDeal?.id == deal.id && messages.isNotEmpty) {
      selectedDeal = deal;
      _upsertDealLocally(deal);
      _markDealAsRead(deal.id);
      update();
      return;
    }

    _upsertDealLocally(deal);
    isLoadingOlderMessages = false;
    _rememberDraft();
    selectedDeal = deal;
    unawaited(_subscribeToSelectedDeal());
    _restoringDraft = true;
    messageController.text = _draftText[deal.id] ?? '';
    selectedAttachments = List.of(_draftAttachments[deal.id] ?? const <File>[]);
    editingMessage = _draftEdits[deal.id];
    _restoringDraft = false;
    if (showContactDealHistory) {
      final p = deal.contactPhone?.trim();
      if (p == null ||
          p.isEmpty ||
          _fullHistoryAnchorPhone == null ||
          p != _fullHistoryAnchorPhone) {
        showContactDealHistory = false;
        _fullHistoryAnchorPhone = null;
      }
    }
    _markDealAsRead(deal.id);
    final cacheKey = _messageCacheKey(deal.id);
    final cachedMessages = _messagesCache[cacheKey];
    if (cachedMessages == null) messages = const [];
    if (cachedMessages != null) {
      messages = cachedMessages;
      _currentMessagesPage = _messagesPageCache[cacheKey] ?? 1;
      hasOlderMessages = _hasOlderCache[cacheKey] ?? false;
      messagesErrorMessage = null;
      update();
      _scrollToBottom();
    }

    await loadMessagesForSelectedDeal(
      showLoader: !silentLoading && cachedMessages == null,
      refresh: cachedMessages != null,
    );
  }

  Future<void> loadMessagesForSelectedDeal({
    bool refresh = false,
    bool showLoader = true,
  }) async {
    final deal = selectedDeal;
    if (deal == null) return;
    final requestId = ++_messagesRequestId;
    final cacheKey = _messageCacheKey(deal.id);

    if (showLoader) {
      isLoadingMessages = true;
    }
    if (refresh) {
      isRefreshing = true;
    }
    messagesErrorMessage = null;
    update();

    final result = await getDealMessagesUseCase(
      GetDealMessagesParams(
        dealId: deal.id,
        page: 1,
        perPage: _messagesPerPage,
        fullHistory: showContactDealHistory,
      ),
    );

    // The agent may have selected another conversation while this page was
    // loading. Cache the old result, but never paint it into the new chat.
    if (selectedDeal?.id != deal.id || cacheKey != _messageCacheKey(deal.id)) {
      isLoadingOlderMessages = false;
      update();
      return;
    }
    if (requestId != _messagesRequestId || selectedDeal?.id != deal.id) {
      return;
    }

    result.fold(
      (failure) {
        if (showContactDealHistory && failure.code == 403) {
          showContactDealHistory = false;
          _fullHistoryAnchorPhone = null;
          messagesErrorMessage = null;
          if (showLoader) {
            isLoadingMessages = false;
          }
          isRefreshing = false;
          update();
          AppMessages.showSnackBar(
            type: ErrorType.warning,
            title: 'info'.tr,
            message: 'full_history_forbidden'.tr,
          );
          unawaited(
            loadMessagesForSelectedDeal(refresh: true, showLoader: showLoader),
          );
          return;
        }
        if (failure.code == 403 || failure.code == 404) {
          _invalidateVisibility(deal.id);
          return;
        }
        messagesErrorMessage = failure.message ?? 'failed_to_load_messages'.tr;
        if (showLoader) {
          isLoadingMessages = false;
        }
        isRefreshing = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: messagesErrorMessage,
        );
      },
      (paginator) {
        final loadedMessages = _sortedUniqueMessages(
          List<DealMessage>.from(paginator.data),
        );
        loadedMessages.sort(
          (a, b) => a.messageTimestamp.compareTo(b.messageTimestamp),
        );
        messages = loadedMessages;
        _currentMessagesPage = 1;
        hasOlderMessages = paginator.hasMorePages;
        _messagesCache[cacheKey] = loadedMessages;
        _messagesPageCache[cacheKey] = 1;
        _hasOlderCache[cacheKey] = paginator.hasMorePages;
        if (showLoader) {
          isLoadingMessages = false;
        }
        isRefreshing = false;
        update();
        _scrollToBottom();
      },
    );
  }

  Future<void> loadOlderMessages() async {
    final deal = selectedDeal;
    if (deal == null || !hasOlderMessages || isLoadingOlderMessages) return;

    isLoadingOlderMessages = true;
    update();

    final cacheKey = _messageCacheKey(deal.id);
    final requestId = _messagesRequestId;
    final nextPage = _currentMessagesPage + 1;
    final result = await getDealMessagesUseCase(
      GetDealMessagesParams(
        dealId: deal.id,
        page: nextPage,
        perPage: _messagesPerPage,
        fullHistory: showContactDealHistory,
      ),
    );

    if (selectedDeal?.id != deal.id ||
        cacheKey != _messageCacheKey(deal.id) ||
        requestId != _messagesRequestId) {
      return;
    }

    result.fold(
      (failure) {
        isLoadingOlderMessages = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: failure.message ?? 'failed_to_load_messages'.tr,
        );
      },
      (paginator) {
        final older = List<DealMessage>.from(paginator.data);
        final merged = _sortedUniqueMessages([...older, ...messages]);
        messages = merged;
        _currentMessagesPage = nextPage;
        hasOlderMessages = paginator.hasMorePages;
        _messagesCache[cacheKey] = merged;
        _messagesPageCache[cacheKey] = nextPage;
        _hasOlderCache[cacheKey] = paginator.hasMorePages;
        isLoadingOlderMessages = false;
        update();
      },
    );
  }

  Future<void> sendCurrentMessage() async {
    final deal = selectedDeal;
    final text = messageController.text.trim();
    if (editingMessage != null) {
      await _updateCurrentMessage(text);
      return;
    }
    final hasAttachment = selectedAttachments.isNotEmpty;
    if (deal == null || (!hasAttachment && text.isEmpty) || isSendingMessage) {
      return;
    }

    if (!deal.isOpen) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'info'.tr,
        message: 'deal_closed_cannot_send'.tr,
      );
      return;
    }

    isSendingMessage = true;
    update();

    final attachmentsToSend = List<File>.from(selectedAttachments);
    final revision = _visibilityRevision;

    if (attachmentsToSend.isEmpty) {
      final result = await _sendMessageWithOptionalRetry(
        dealId: deal.id,
        messageBody: text.isEmpty ? null : text,
        messageType: 'conversation',
        mediaPath: null,
      );
      if (revision != _visibilityRevision) {
        isSendingMessage = false;
        update();
        return;
      }
      result.fold(
        (failure) {
          isSendingMessage = false;
          update();
          AppMessages.showSnackBar(
            type: ErrorType.error,
            title: 'error'.tr,
            message: failure.message ?? 'failed_to_send_message'.tr,
          );
        },
        (message) {
          _clearSentDraft(deal.id, text, attachmentsToSend);
          if (selectedDeal?.id == deal.id) {
            messages = _sortedUniqueMessages([...messages, message]);
            _updateSelectedDealLastMessage(message);
            _messagesCache[_messageCacheKey(deal.id)] = messages;
            _scrollToBottom();
          } else {
            final cached =
                _messagesCache[_messageCacheKey(deal.id)] ?? const [];
            _messagesCache[_messageCacheKey(deal.id)] = _sortedUniqueMessages([
              ...cached,
              message,
            ]);
          }
          isSendingMessage = false;
          update();
        },
      );
      return;
    }

    for (var i = 0; i < attachmentsToSend.length; i++) {
      final file = attachmentsToSend[i];
      final messageBody = i == 0 && text.isNotEmpty ? text : null;
      final result = await _sendMessageWithOptionalRetry(
        dealId: deal.id,
        messageBody: messageBody,
        messageType: _attachmentTypeFor(file),
        mediaPath: file.path,
      );
      if (revision != _visibilityRevision) {
        isSendingMessage = false;
        update();
        return;
      }
      final failed = result.fold((failure) => failure, (_) => null);
      if (failed != null) {
        isSendingMessage = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: failed.message ?? 'failed_to_send_message'.tr,
        );
        return;
      }
      final sent = result.fold<DealMessage?>((_) => null, (message) => message);
      if (sent != null) {
        // Clear each confirmed upload immediately. A later failure must not
        // leave already-sent files in the draft to be duplicated on retry.
        _clearSentDraft(deal.id, i == 0 ? text : '', [file]);
        if (selectedDeal?.id == deal.id) {
          messages = _sortedUniqueMessages([...messages, sent]);
          _updateSelectedDealLastMessage(sent);
          _messagesCache[_messageCacheKey(deal.id)] = messages;
          _scrollToBottom();
        } else {
          final cached = _messagesCache[_messageCacheKey(deal.id)] ?? const [];
          _messagesCache[_messageCacheKey(deal.id)] = _sortedUniqueMessages([
            ...cached,
            sent,
          ]);
        }
        update();
      }
    }

    isSendingMessage = false;
    update();
    if (selectedDeal?.id == deal.id) _scrollToBottom();
  }

  Future<Either<Failure, DealMessage>> _sendMessageWithOptionalRetry({
    required int dealId,
    required String? messageBody,
    required String? messageType,
    required String? mediaPath,
    int? locationId,
  }) async {
    var result = await sendMessageUseCase(
      SendMessageParams(
        dealId: dealId,
        messageBody: messageBody,
        // Backend accepts:
        // conversation,imageMessage,videoMessage,audioMessage,documentMessage,
        // stickerMessage,locationMessage,pollMessage
        messageType: messageType,
        fromMe: true,
        mediaPath: mediaPath,
        locationId: locationId,
      ),
    );

    final shouldRetryWithoutType = result.fold((failure) {
      final msg = (failure.message ?? '').toLowerCase();
      return msg.contains('نوع الرسالة غير صالح') ||
          msg.contains('message type') ||
          msg.contains('message_type');
    }, (_) => false);

    if (shouldRetryWithoutType) {
      result = await sendMessageUseCase(
        SendMessageParams(
          dealId: dealId,
          messageBody: messageBody,
          messageType: null,
          fromMe: true,
          mediaPath: mediaPath,
          locationId: locationId,
        ),
      );
    }
    return result;
  }

  Future<void> loadCompanyLocations({bool force = false}) async {
    if (isLoadingCompanyLocations) return;
    if (!force && companyLocations.isNotEmpty) return;

    isLoadingCompanyLocations = true;
    companyLocationsErrorMessage = null;
    update();

    final result = await getCompanyLocationsUseCase(
      const GetCompanyLocationsParams(activeOnly: true),
    );

    result.fold(
      (failure) {
        companyLocationsErrorMessage =
            failure.message ?? 'failed_to_load_locations'.tr;
        isLoadingCompanyLocations = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: companyLocationsErrorMessage,
        );
      },
      (locations) {
        companyLocations = locations;
        isLoadingCompanyLocations = false;
        update();
      },
    );
  }

  Future<void> sendLocationMessage(int locationId) async {
    final deal = selectedDeal;
    if (deal == null || isSendingMessage) return;
    if (!deal.isOpen) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'info'.tr,
        message: 'deal_closed_cannot_send'.tr,
      );
      return;
    }

    isSendingMessage = true;
    update();

    final result = await _sendMessageWithOptionalRetry(
      dealId: deal.id,
      messageBody: null,
      messageType: null,
      mediaPath: null,
      locationId: locationId,
    );

    result.fold(
      (failure) {
        isSendingMessage = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: failure.message ?? 'failed_to_send_message'.tr,
        );
      },
      (message) {
        if (selectedDeal?.id != deal.id) {
          isSendingMessage = false;
          update();
          return;
        }
        messages = _sortedUniqueMessages([...messages, message]);
        _updateSelectedDealLastMessage(message);
        if (selectedDeal != null) {
          _messagesCache[_messageCacheKey(selectedDeal!.id)] = messages;
        }
        isSendingMessage = false;
        update();
        _scrollToBottom();
      },
    );
  }

  void startEditingMessage(DealMessage message) {
    if (!canEditMessage(message)) return;
    editingMessage = message;
    messageController.text = message.messageBody ?? '';
    messageController.selection = TextSelection.fromPosition(
      TextPosition(offset: messageController.text.length),
    );
    hideEmojiPicker();
    clearAttachment();
    _rememberDraft();
    update();
  }

  void cancelEditingMessage() {
    editingMessage = null;
    messageController.clear();
    _rememberDraft();
    update();
  }

  Future<void> _updateCurrentMessage(String text) async {
    final message = editingMessage;
    if (message == null || isUpdatingMessage) return;
    if (text.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'info'.tr,
        message: 'message_text_required'.tr,
      );
      return;
    }

    isUpdatingMessage = true;
    update();

    final result = await updateMessageUseCase(
      UpdateMessageParams(messageId: message.id, messageBody: text),
    );

    result.fold(
      (failure) {
        isUpdatingMessage = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: failure.message ?? 'failed_to_update_message'.tr,
        );
      },
      (updatedMessage) {
        _replaceMessageInState(updatedMessage);
        _draftEdits.remove(message.dealId);
        if (selectedDeal?.id == message.dealId &&
            editingMessage?.id == message.id) {
          editingMessage = null;
          if (messageController.text.trim() == text) messageController.clear();
          _rememberDraft();
        } else if ((_draftText[message.dealId] ?? '').trim() == text) {
          _draftText.remove(message.dealId);
        }
        isUpdatingMessage = false;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.success,
          title: 'success'.tr,
          message: 'message_updated_successfully'.tr,
        );
      },
    );
  }

  Future<void> deleteMessage(DealMessage message) async {
    if (deletingMessageId != null || !canDeleteMessage(message)) return;
    deletingMessageId = message.id;
    update();
    final result = await deleteMessageUseCase(
      DeleteMessageParams(messageId: message.id),
    );
    result.fold(
      (failure) {
        deletingMessageId = null;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.error,
          title: 'error'.tr,
          message: failure.message ?? 'failed_to_delete_message'.tr,
        );
      },
      (_) {
        if (editingMessage?.id == message.id) {
          editingMessage = null;
          messageController.clear();
        }
        _removeMessageFromState(message);
        deletingMessageId = null;
        update();
        AppMessages.showSnackBar(
          type: ErrorType.success,
          title: 'success'.tr,
          message: 'message_deleted_successfully'.tr,
        );
      },
    );
  }

  bool canEditMessage(DealMessage message) {
    return message.fromMe &&
        message.id > 0 &&
        _hasValidProviderMessageId(message) &&
        message.messageType == 'conversation' &&
        message.editedAt == null &&
        (message.messageBody?.trim().isNotEmpty ?? false);
  }

  bool canDeleteMessage(DealMessage message) {
    return message.fromMe &&
        message.id > 0 &&
        _hasValidProviderMessageId(message);
  }

  bool _hasValidProviderMessageId(DealMessage message) {
    final providerId = int.tryParse(message.messageId);
    return providerId != null && providerId > 0;
  }

  Future<void> initializeReverb() async {
    final user = GlobalController.to.user;
    final userId = user?.id;
    if (userId == null) return;

    final token = GlobalController.to.token;
    if (token == null || token.isEmpty) return;

    try {
      _reverbService = ReverbService(
        appKey: AppConfig.reverbAppKey,
        host: AppConfig.reverbHost,
        port: AppConfig.reverbPort,
        scheme: AppConfig.reverbScheme,
        apiBaseUrl: AppConfig.baseURL,
        authToken: token,
      );

      _reverbService!.onConnected = () {
        _isReverbConnected = true;
        update();
      };
      _reverbService!.onConnectionError = (_) {
        _isReverbConnected = false;
        update();
      };
      _reverbService!.onConnectionClosed = () {
        _isReverbConnected = false;
        update();
      };
      _reverbService!.onSubscriptionSucceeded = (channel) {
        if (channel == 'private-crm.agent.$userId') _invalidateVisibility(null);
      };
      _reverbService!.onMessageReceived = handleRealtimeMessage;
      _reverbService!.onDealHistoryUpdated = handleRealtimeDealUpdate;

      await _reverbService!.connect();
      await Future.delayed(const Duration(seconds: 1));

      if (_reverbService!.isConnected && _reverbService!.socketId != null) {
        await _reverbService!.subscribeToCrmAgent(userId);
        _subscribedChannelNames.add('private-crm.agent.$userId');
        await _subscribeToSelectedDeal();

        if (user != null && _isAdmin(user)) {
          await _reverbService!.subscribeToCrmVisualization();
          _subscribedChannelNames.add('private-crm.visualization');
        }
      }
    } catch (e) {
      _isReverbConnected = false;
      if (kDebugMode) {
        print('❌ Error initializing Reverb: $e');
      }
      update();
    }
  }

  static bool _isAdmin(User user) {
    return user.roles.any((role) => role.toLowerCase().contains('admin'));
  }

  Future<void> _subscribeToSelectedDeal() async {
    final service = _reverbService;
    final dealId = selectedDeal?.id;
    if (service == null ||
        !service.isConnected ||
        _subscribedDealId == dealId) {
      return;
    }
    if (_subscribedDealId != null) {
      final oldChannel = 'private-deal.$_subscribedDealId';
      service.unsubscribeFromChannel(oldChannel);
      _subscribedChannelNames.remove(oldChannel);
      _subscribedDealId = null;
    }
    if (dealId == null) return;
    try {
      await service.subscribeToDealMessages(dealId);
      final channel = 'private-deal.$dealId';
      if (selectedDeal?.id != dealId || isClosed) {
        service.unsubscribeFromChannel(channel);
        return;
      }
      _subscribedDealId = dealId;
      _subscribedChannelNames.add(channel);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Could not subscribe to selected conversation: $error');
      }
    }
  }

  void handleRealtimeMessage(Map<String, dynamic> data) {
    try {
      final messageData = data['message'] as Map<String, dynamic>?;
      final dealData = data['deal'] as Map<String, dynamic>?;
      if (messageData == null || dealData == null) return;

      final fromMe = messageData['from_me'] as bool? ?? false;
      final dealId = (dealData['id'] as num?)?.toInt();
      if (dealId == null) return;
      if (_revokedDeals.contains(dealId)) {
        unawaited(loadDeals(refresh: true));
        return;
      }

      final upserted = _upsertDealWithMessage(
        dealData: dealData,
        messageData: messageData,
      );
      _playIncomingNotificationIfNeeded(
        messageData,
        fromMe: fromMe,
        dealId: dealId,
      );
      if (!upserted) {
        unawaited(loadDeals(refresh: true));
      }
      final incomingKey =
          '$dealId:${messageData['db_id'] ?? messageData['message_id'] ?? messageData['id']}';
      final firstIncoming = !fromMe && _seenIncomingMessages.add(incomingKey);
      if (_seenIncomingMessages.length > 500) {
        _seenIncomingMessages.remove(_seenIncomingMessages.first);
      }
      if (firstIncoming && selectedDeal?.id != dealId) {
        _incrementUnreadForDeal(dealId);
      }

      // Delivery-status webhooks broadcast the existing outgoing message again.
      // Replace it in place so pending/sent/delivered ticks update immediately.
      if (selectedDeal?.id == dealId && fromMe) {
        final message = _messageFromReverbPayload(messageData, selectedDeal!);
        messages = _sortedUniqueMessages([...messages, message]);
        _messagesCache[_messageCacheKey(dealId)] = messages;
      }

      // Add incoming websocket message directly for selected chat.
      if (selectedDeal?.id == dealId && !fromMe) {
        final message = _messageFromReverbPayload(messageData, selectedDeal!);
        messages = _sortedUniqueMessages([...messages, message]);
        _messagesCache[_messageCacheKey(dealId)] = messages;
        update();
        _scrollToBottom();
      }
      _applySearch();
      update();
    } catch (e) {
      if (kDebugMode) print('❌ Error handling message.received: $e');
    }
  }

  void handleRealtimeDealUpdate(Map<String, dynamic> data) {
    try {
      final change = InboxVisibilityChange.parse(data);
      if (change != null) {
        _invalidateVisibility(change.dealId);
        return;
      }
      final dealData = data['deal'] as Map<String, dynamic>?;
      if (dealData == null) return;

      final dealId = (dealData['id'] as num?)?.toInt();
      if (dealId == null) return;
      if (_revokedDeals.contains(dealId)) {
        unawaited(loadDeals(refresh: true));
        return;
      }
      final actionType = (data['action_type'] as String?)?.toLowerCase();
      final wasKnownDeal = allDeals.any((deal) => deal.id == dealId);

      final newStatus = dealData['status'] as String?;
      if (newStatus != null && newStatus != 'open') {
        _removeDealById(dealId);
        if (selectedDeal?.id == dealId) {
          selectedDeal = null;
          messages = const [];
          unawaited(_subscribeToSelectedDeal());
        }
        _unreadCountByDealId.remove(dealId);
        _newDealIds.remove(dealId);
        update();
        return;
      }

      final messageData = data['message'] as Map<String, dynamic>?;
      final upserted = _upsertDealWithMessage(
        dealData: dealData,
        messageData: messageData,
      );
      _playIncomingNotificationIfNeeded(
        messageData,
        fromMe: messageData?['from_me'] as bool? ?? false,
        dealId: dealId,
      );

      if (selectedDeal?.id == dealId && messageData != null) {
        final message = _messageFromReverbPayload(messageData, selectedDeal!);
        messages = _sortedUniqueMessages([...messages, message]);
        _messagesCache[_messageCacheKey(dealId)] = messages;
        _markDealAsRead(dealId);
        update();
        _scrollToBottom();
      }

      if (actionType == 'new' && !wasKnownDeal) {
        if (selectedDeal?.id != dealId) _newDealIds.add(dealId);
        _applySearch();
        update();
        if (!upserted) {
          unawaited(loadDeals(refresh: true));
        }
        AppMessages.showSnackBar(
          type: ErrorType.info,
          title: 'crm'.tr,
          message: 'new_deal_received'.tr,
        );
        if (messageData == null) {
          unawaited(notificationService.notify(eventKey: 'deal:$dealId:new'));
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error handling deal.history.updated: $e');
    }
  }

  bool _upsertDealWithMessage({
    required Map<String, dynamic> dealData,
    Map<String, dynamic>? messageData,
  }) {
    final dealId = (dealData['id'] as num?)?.toInt();
    if (dealId == null) return false;
    if (dealData['status'] != null && dealData['status'] != 'open') {
      _removeDealById(dealId);
      update();
      return true;
    }

    final existingIndex = allDeals.indexWhere((deal) => deal.id == dealId);
    Deal? baseDeal;

    if (existingIndex >= 0) {
      baseDeal = allDeals[existingIndex];
    } else if (selectedDeal?.id == dealId) {
      // Selected chat may be outside the loaded page list.
      baseDeal = selectedDeal;
    } else {
      if (!DealModel.canParseFromJson(dealData)) return false;
      try {
        baseDeal = DealModel.fromJson(dealData);
      } catch (_) {
        return false;
      }
    }

    if (baseDeal == null) return false;

    if (!baseDeal.isOpen || baseDeal.status != 'open') return false;

    final lastMessage = messageData != null
        ? DealLastMessageModel.fromReverbPayload(
            messageData,
            baseDeal.id,
            baseDeal.crmSessionId,
          )
        : baseDeal.lastMessage;

    final updatedDeal = DealModel.fromDealWithLastMessage(
      baseDeal,
      lastMessage,
    );

    if (existingIndex >= 0) {
      final next = List<Deal>.from(allDeals)..removeAt(existingIndex);
      allDeals = [updatedDeal, ...next];
    } else {
      allDeals = [updatedDeal, ...allDeals];
    }

    if (selectedDeal?.id == updatedDeal.id) {
      selectedDeal = updatedDeal;
    }

    _sortDealsByLatestMessage();
    _applySearch();
    update();
    return true;
  }

  void _invalidateVisibility(int? dealId) {
    DealDialog.dismiss(dealId);
    _visibilityRevision++;
    _messagesRequestId++;
    isLoadingDeals = false;
    isLoadingMoreDeals = false;
    isLoadingOlderMessages = false;
    isRefreshing = false;
    isLoadingMessages = false;
    if (dealId == null) {
      _revokedDeals.addAll(allDeals.map((deal) => deal.id));
      if (selectedDeal != null) _revokedDeals.add(selectedDeal!.id);
      allDeals = const [];
      _draftText.clear();
      _draftEdits.clear();
      _draftAttachments.clear();
      _unreadCountByDealId.clear();
      _newDealIds.clear();
    } else {
      _revokedDeals.add(dealId);
      _removeDealById(dealId);
      _draftText.remove(dealId);
      _draftEdits.remove(dealId);
      _draftAttachments.remove(dealId);
      _unreadCountByDealId.remove(dealId);
      _newDealIds.remove(dealId);
    }
    // A cached full-history page can include deals beyond its selected deal.
    _messagesCache.clear();
    _messagesPageCache.clear();
    _hasOlderCache.clear();
    if (dealId == null || selectedDeal?.id == dealId) {
      selectedDeal = null;
      messages = const [];
      selectedAttachments = const [];
      editingMessage = null;
      messageController.clear();
      hasOlderMessages = false;
      showContactDealHistory = false;
      _fullHistoryAnchorPhone = null;
      unawaited(_subscribeToSelectedDeal());
    } else if (selectedDeal != null) {
      if (showContactDealHistory) messages = const [];
      unawaited(loadMessagesForSelectedDeal(refresh: true));
    }
    _applySearch();
    update();
    if (dealId == null) unawaited(loadDeals(refresh: true));
  }

  void _removeDealById(int dealId) {
    allDeals = allDeals.where((deal) => deal.id != dealId).toList();
    filteredDeals = filteredDeals.where((deal) => deal.id != dealId).toList();
    _unreadCountByDealId.remove(dealId);
    _newDealIds.remove(dealId);
  }

  DealMessage _messageFromReverbPayload(
    Map<String, dynamic> payload,
    Deal deal,
  ) {
    final timestamp =
        (payload['timestamp'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final dbId = (payload['db_id'] as num?)?.toInt();
    final matches = messages.where(
      (message) => dbId != null && message.id == dbId,
    );
    final existing = matches.isEmpty ? null : matches.first;
    final messageId =
        payload['message_id']?.toString() ??
        existing?.messageId ??
        payload['id']?.toString() ??
        'ws_${timestamp}_${deal.id}';

    final createdAt = DateTime.fromMillisecondsSinceEpoch(
      _normalizeUnixToMillis(timestamp),
    );
    final crmSession =
        deal.crmSession ??
        CrmSession(
          id: deal.crmSessionId,
          sessionId: '',
          userId: deal.userId,
          contactGroupId: 0,
          sessionName: null,
          phoneNumber: null,
          apiKey: '',
          status: 'active',
          createdAt: createdAt,
          updatedAt: DateTime.now(),
        );

    return DealMessage(
      id: ((payload['db_id'] as num?)?.toInt()) ?? 0,
      dealId: deal.id,
      crmSessionId: deal.crmSessionId,
      messageId: messageId,
      fromMe: payload['from_me'] as bool? ?? false,
      isAutoWelcome: existing?.isAutoWelcome ?? false,
      isWorkflowMessage: existing?.isWorkflowMessage ?? false,
      remoteJid: (payload['remote_jid'] as String?) ?? '',
      senderPn: payload['sender_pn'] as String?,
      cleanedSenderPn: (payload['cleaned_sender_pn'] as String?) ?? '',
      senderLid: payload['sender_lid'] as String?,
      addressingMode: payload['addressing_mode'] as String?,
      messageTimestamp: timestamp,
      pushName: payload['push_name'] as String?,
      broadcast: false,
      status: (payload['status'] as num?)?.toInt() ?? existing?.status,
      editedAt: existing?.editedAt,
      messageType: (payload['message_type'] as String?) ?? 'conversation',
      messageTypeDisplay:
          (payload['message_type_display'] as String?) ??
          (payload['message_type'] as String?) ??
          'conversation',
      messageBody: existing?.editedAt != null
          ? existing?.messageBody
          : payload['message_body'] as String?,
      verifiedBizName: payload['verified_biz_name'] as String?,
      hasMediaContent:
          payload['has_media'] as bool? ??
          payload['has_media_content'] as bool? ??
          false,
      mediaUrl: payload['media_url'] as String?,
      mediaType: payload['media_type'] as String?,
      mediaFileSha256: payload['media_file_sha256'] as String?,
      mediaFileLength:
          (payload['media_file_length'] as num?)?.toInt() ??
          existing?.mediaFileLength,
      mediaHeight: (payload['media_height'] as num?)?.toInt(),
      mediaWidth: (payload['media_width'] as num?)?.toInt(),
      pollData: payload['poll_data'],
      contextInfo: payload['quoted_message'] ?? existing?.contextInfo,
      crmSession: existing?.crmSession ?? crmSession,
      sourceDeal: existing?.sourceDeal,
      createdAt: existing?.createdAt ?? createdAt,
      updatedAt: DateTime.now(),
    );
  }

  void _updateSelectedDealLastMessage(DealMessage message) {
    final currentSelected = selectedDeal;
    if (currentSelected == null || currentSelected.id != message.dealId) return;

    final lastMessage = DealLastMessageModel.fromReverbPayload(
      {
        'id': message.messageId,
        'db_id': message.id,
        'from_me': message.fromMe,
        'message_type': message.messageType,
        'message_type_display': message.messageTypeDisplay,
        'message_body': message.messageBody,
        'timestamp': message.messageTimestamp,
        'has_media_content': message.hasMediaContent,
        'media_url': message.mediaUrl,
        'media_type': message.mediaType,
      },
      currentSelected.id,
      currentSelected.crmSessionId,
    );

    final updated = DealModel.fromDealWithLastMessage(
      currentSelected,
      lastMessage,
    );
    selectedDeal = updated;
    final idx = allDeals.indexWhere((deal) => deal.id == updated.id);
    if (idx >= 0) {
      final next = List<Deal>.from(allDeals)..removeAt(idx);
      allDeals = [updated, ...next];
      _sortDealsByLatestMessage();
      _applySearch();
    }
  }

  void _replaceMessageInState(DealMessage updatedMessage) {
    if (messages.any((message) => message.id == updatedMessage.id)) {
      messages = _sortedUniqueMessages([...messages, updatedMessage]);
      if (selectedDeal != null) {
        _messagesCache[_messageCacheKey(selectedDeal!.id)] = messages;
      }
      _refreshSelectedDealLastMessageFromMessages();
    }
  }

  void _removeMessageFromState(DealMessage message) {
    messages = messages.where((m) => m.id != message.id).toList();
    if (selectedDeal != null) {
      _messagesCache[_messageCacheKey(selectedDeal!.id)] = messages;
    }
    _refreshSelectedDealLastMessageFromMessages();
  }

  void _refreshSelectedDealLastMessageFromMessages() {
    final currentSelected = selectedDeal;
    if (currentSelected == null) return;
    if (messages.isEmpty) return;
    final latest = messages.last;
    _updateSelectedDealLastMessage(latest);
  }

  void _sortDealsByLatestMessage() {
    final sorted = List<Deal>.from(allDeals)
      ..sort((a, b) {
        final aTs = _dealOrderingTimestamp(a);
        final bTs = _dealOrderingTimestamp(b);
        return bTs.compareTo(aTs);
      });
    allDeals = sorted;
  }

  int _dealOrderingTimestamp(Deal deal) {
    return deal.lastMessage?.messageTimestamp ??
        deal.createdAt.millisecondsSinceEpoch ~/ 1000;
  }

  void _incrementUnreadForDeal(int dealId) {
    _unreadCountByDealId[dealId] = unreadCountForDeal(dealId) + 1;
  }

  void _markDealAsRead(int dealId) {
    _unreadCountByDealId.remove(dealId);
    _newDealIds.remove(dealId);
    _applySearch();
  }

  void _playIncomingNotificationIfNeeded(
    Map<String, dynamic>? messageData, {
    required bool fromMe,
    int? dealId,
  }) {
    if (fromMe || messageData == null) return;

    final rawMessageId =
        messageData['id']?.toString() ?? messageData['message_id']?.toString();
    final rawTimestamp = (messageData['timestamp'] as num?)?.toInt();
    final uniqueKey =
        rawMessageId ?? (rawTimestamp != null ? 'ts_$rawTimestamp' : null);
    if (uniqueKey == null) return;
    final resolvedDealId =
        dealId ??
        (messageData['deal_id'] as num?)?.toInt() ??
        selectedDeal?.id ??
        0;
    unawaited(
      notificationService.notify(
        eventKey: 'message:$resolvedDealId:$uniqueKey',
      ),
    );
  }

  Future<void> hideContactDealHistoryPanel() async {
    showContactDealHistory = false;
    _fullHistoryAnchorPhone = null;
    update();
    await loadMessagesForSelectedDeal(refresh: true, showLoader: false);
  }

  Future<void> enableFullCustomerHistoryFromMenu() async {
    final phone = selectedDeal?.contactPhone?.trim();
    if (phone == null || phone.isEmpty) {
      AppMessages.showSnackBar(
        type: ErrorType.warning,
        title: 'info'.tr,
        message: 'contact_phone_required_for_history'.tr,
      );
      return;
    }
    showContactDealHistory = true;
    _fullHistoryAnchorPhone = phone;
    update();
    await loadMessagesForSelectedDeal(refresh: true, showLoader: true);
  }

  List<Deal> _deduplicateDeals(List<Deal> deals) {
    final map = <int, Deal>{};
    for (final deal in deals) {
      map[deal.id] = deal;
    }
    return map.values.toList();
  }

  void _upsertDealLocally(Deal deal) {
    if (!deal.isOpen || deal.status != 'open') {
      _removeDealById(deal.id);
      return;
    }
    final existingIndex = allDeals.indexWhere((item) => item.id == deal.id);
    if (existingIndex >= 0) {
      final next = List<Deal>.from(allDeals)..removeAt(existingIndex);
      allDeals = [deal, ...next];
    } else {
      allDeals = [deal, ...allDeals];
    }
    _sortDealsByLatestMessage();
    _applySearch();
  }

  void _applySearch() {
    final q = searchQuery.toLowerCase();
    filteredDeals = allDeals.where((deal) {
      if (attentionOnly && !isNewDeal(deal.id) && !hasUnreadForDeal(deal.id)) {
        return false;
      }
      final name = (deal.contactName ?? '').toLowerCase();
      final phone = (deal.contactPhone ?? '').toLowerCase();
      final title = (deal.title ?? '').toLowerCase();
      return q.isEmpty ||
          name.contains(q) ||
          phone.contains(q) ||
          title.contains(q);
    }).toList();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!messagesScrollController.hasClients) return;
      messagesScrollController.animateTo(
        messagesScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _rememberDraft() {
    final id = selectedDeal?.id;
    if (id == null || _restoringDraft) return;
    _draftText[id] = messageController.text;
    _draftAttachments[id] = List.of(selectedAttachments);
    if (editingMessage == null) {
      _draftEdits.remove(id);
    } else {
      _draftEdits[id] = editingMessage!;
    }
  }

  void _clearSentDraft(
    int dealId,
    String sentText,
    List<File> sentAttachments,
  ) {
    // A reply may complete after the agent switches to another customer or
    // starts a new draft. Clear only the content captured by this request.
    if ((_draftText[dealId] ?? '').trim() == sentText) {
      _draftText.remove(dealId);
      if (selectedDeal?.id == dealId &&
          messageController.text.trim() == sentText) {
        messageController.clear();
      }
    }
    final paths = sentAttachments.map((file) => file.path).toSet();
    _draftAttachments[dealId] = (_draftAttachments[dealId] ?? const <File>[])
        .where((file) => !paths.contains(file.path))
        .toList();
    if (selectedDeal?.id == dealId) {
      selectedAttachments = selectedAttachments
          .where((file) => !paths.contains(file.path))
          .toList();
      _rememberDraft();
    }
  }

  List<DealMessage> _sortedUniqueMessages(List<DealMessage> source) {
    final map = <String, DealMessage>{};
    for (final message in source) {
      final key = message.id > 0
          ? 'db:${message.id}'
          : 'provider:${message.messageId}';
      final existing = map[key];
      final oldStatus = existing?.status ?? 1;
      final newStatus = message.status ?? 1;
      if (existing != null &&
          message.fromMe &&
          ((oldStatus >= 3 && newStatus == 0) ||
              (newStatus > 0 && oldStatus > newStatus))) {
        map[key] = message.withStatus(existing.status!);
      } else {
        map[key] = message;
      }
    }
    final list = map.values.toList();
    list.sort((a, b) => a.messageTimestamp.compareTo(b.messageTimestamp));
    return list;
  }

  void _onMessagesScroll() {
    if (!messagesScrollController.hasClients) return;
    final position = messagesScrollController.position;
    if (position.pixels <= 80) {
      loadOlderMessages();
    }
  }

  int _normalizeUnixToMillis(int rawTimestamp) {
    if (rawTimestamp <= 0) return 0;
    // Some payloads arrive in seconds and others in milliseconds.
    return rawTimestamp >= 1000000000000 ? rawTimestamp : rawTimestamp * 1000;
  }
}
