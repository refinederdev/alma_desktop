"""Create a local research board from the returned Mobbin metadata and images."""
import html
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
directory = ROOT / "docs/ui-rebuild"
research = json.loads((directory / "research-results.json").read_text())
labels = {
    "inbox": "Conversation workspace", "deals": "Deals and customer lists",
    "travel_context": "Travel context", "workspace": "Workspace search",
    "calls": "Call search and related results", "operations": "Activity and payment status",
    "account": "Language and appearance", "system_states": "Connection recovery",
    "calls_mobile": "WhatsApp call context", "calls_active": "Active calls",
    "notifications": "Notifications", "signin": "Sign in recovery",
    "flow_assignment": "Assignment sequences", "flow_attachment": "Attachment sequences",
    "flow_reply": "Reply sequences",
    "aviation_dashboard": "Travel dashboard and illustration",
    "illustrated_dashboard": "Illustrated operational overview",
}
sections = []
for search in research["searches"]:
    group = search["group"]
    cards = []
    screens = search.get("screens", [])
    for flow in search.get("flows", []):
        screens += [{"id": screen["screen_id"], "app_name": flow["app_name"],
                     "mobbin_url": flow["mobbin_url"],
                     "detail": f"{flow['name']} — {screen['position']} of {flow['screen_count']}"}
                    for screen in flow["screens"]]
    for screen in screens:
        title = screen["app_name"]
        detail = screen.get("detail", "Screen reference")
        image = f"reference-images/{screen['id']}.jpg"
        cards.append(f'''<article data-search="{html.escape((title+' '+detail).lower())}">
          <button class="image" data-image="{image}" aria-label="Enlarge {html.escape(title)} reference">
            <img loading="lazy" src="{image}" alt="{html.escape(title+' '+detail)}"></button>
          <div class="caption"><div><strong>{html.escape(title)}</strong><p>{html.escape(detail)}</p></div>
            <a href="{html.escape(screen['mobbin_url'])}" target="_blank" rel="noreferrer">Open in Mobbin</a></div></article>''')
    sections.append(f'<section id="{group}" data-group="{group}"><h2>{labels[group]}</h2><p class="query">{html.escape(search["query"])}</p><div class="grid">'+"".join(cards)+'</div></section>')
options = ''.join(f'<option value="{name}">{label}</option>' for name, label in labels.items())
document = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>ALMA Mobbin research board</title><style>
*{box-sizing:border-box}body{margin:0;background:#f3f6f7;color:#162b36;font:15px/1.5 system-ui,sans-serif}
header{padding:28px 36px;background:white;border-bottom:1px solid #d7e2e7}h1{font-size:28px;margin:0 0 8px}p{margin:0}
header p{max-width:780px;color:#516975}.filters{display:flex;gap:12px;flex-wrap:wrap;padding-top:20px}
input,select{font:inherit;min-height:44px;padding:8px 12px;border:1px solid #758a94;border-radius:6px;background:white;color:#162b36}
input{width:320px}a{color:#006d67}main{padding:12px 36px 48px;max-width:1920px;margin:auto}h2{margin:28px 0 4px;font-size:20px}
.query{color:#516975;margin:0 0 16px}.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:20px}
article{background:white;border:1px solid #d7e2e7;border-radius:10px;overflow:hidden}.image{width:100%;height:300px;padding:0;border:0;background:#edf3f5;cursor:zoom-in}
img{width:100%;height:100%;object-fit:contain}.caption{display:flex;gap:16px;align-items:center;justify-content:space-between;padding:16px}.caption p{font-size:13px;color:#516975}.caption a{white-space:nowrap}
dialog{max-width:96vw;max-height:96vh;padding:16px;border:1px solid #758a94;border-radius:10px;background:white}dialog::backdrop{background:#162b36b3}
dialog img{display:block;width:auto;max-width:90vw;height:auto;max-height:82vh}dialog button{font:inherit;min-height:44px;border:1px solid #758a94;border-radius:6px;background:white;padding:8px 16px;margin-bottom:12px;cursor:pointer}
:focus-visible{outline:3px solid #086bba;outline-offset:3px}[hidden]{display:none!important}@media(min-width:1680px){.grid{grid-template-columns:repeat(3,minmax(0,1fr))}}@media(max-width:800px){.grid{grid-template-columns:1fr}header,main{padding-left:16px;padding-right:16px}.caption{flex-wrap:wrap}}
</style><header><h1>ALMA Mobbin research board</h1><p>64 screen results and six flows, reviewed for the travel-agent desktop rebuild. Reference screenshots show other products. The selected ALMA direction is documented in the research findings.</p>
<div class="filters"><input id="search" type="search" aria-label="Filter references by product" placeholder="Filter by product"><select id="group" aria-label="Reference category"><option value="all">All categories</option>'''+options+'''</select><a href="research-findings.md">Research findings</a></div></header><main>'''+''.join(sections)+'''</main>
<dialog id="preview"><button id="close">Close preview</button><img id="large" alt="Enlarged Mobbin reference"></dialog>
<script>
const search=document.querySelector('#search'),group=document.querySelector('#group');
function filter(){const q=search.value.toLowerCase();document.querySelectorAll('section').forEach(s=>{let visible=0;s.querySelectorAll('article').forEach(a=>{a.hidden=!a.dataset.search.includes(q);if(!a.hidden)visible++});s.hidden=(group.value!=='all'&&group.value!==s.dataset.group)||!visible})}
search.addEventListener('input',filter);group.addEventListener('change',filter);
const modal=document.querySelector('#preview');document.querySelectorAll('[data-image]').forEach(b=>b.addEventListener('click',()=>{document.querySelector('#large').src=b.dataset.image;document.querySelector('#large').alt=b.querySelector('img').alt;modal.showModal()}));
document.querySelector('#close').addEventListener('click',()=>modal.close());modal.addEventListener('click',e=>{if(e.target===modal)modal.close()});
</script></html>'''
(directory / "research-board.html").write_text(document)
print("Generated docs/ui-rebuild/research-board.html")
