const $=s=>document.querySelector(s);
let db=null;
let data={items:[],locations:[],rates:[],patches:[]};

const t=k=>window.RRDB_I18N?.t(k)||k;
const locale=()=>window.RRDB_I18N?.getLocale()||"fr-FR";
const tr=(x,k)=>x?.[k+"_"+(window.RRDB_I18N?.getLanguage()||"fr")]||x?.[k]||"";
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));

document.querySelectorAll(".tab").forEach(b=>b.addEventListener("click",()=>{
  document.querySelectorAll(".tab,.view").forEach(x=>x.classList.remove("active"));
  b.classList.add("active");
  $("#"+b.dataset.tab).classList.add("active");
}));

function entry(title,meta,body=""){
  return `<div class="entry"><strong>${esc(title)}</strong><div class="meta">${esc(meta)}</div>${body?`<p>${esc(body)}</p>`:""}</div>`;
}

function render(){
  $("#itemCount").textContent=data.items.length;
  $("#locationCount").textContent=data.locations.length;
  $("#patchCount").textContent=data.patches.length;
  $("#itemTotal").textContent=data.items.length;

  const rarities=[...new Set(data.items.map(x=>tr(x,"rarity")).filter(Boolean))];
  const selectedRarity=$("#rarityFilter").value;
  $("#rarityFilter").innerHTML='<option value="">'+esc(t("allRarities"))+'</option>'+rarities.map(x=>`<option value="${esc(x)}">${esc(x)}</option>`).join("");
  $("#rarityFilter").value=selectedRarity;

  renderItems();
  renderLocations();
  renderRates();
  renderPatches();
}

function renderItems(){
  const q=$("#itemSearch").value.toLowerCase();
  const r=$("#rarityFilter").value;
  const results=data.items.filter(x=>
    (!q||JSON.stringify(x).toLowerCase().includes(q)) &&
    (!r||tr(x,"rarity")===r)
  );
  $("#itemsList").innerHTML=results.length
    ?results.map(x=>entry(tr(x,"name"),tr(x,"rarity")||t("unknownRarity"),tr(x,"description"))).join("")
    :'<div class="empty">'+esc(t("noResults"))+'</div>';
}

function renderLocations(){
  const q=$("#locationSearch").value.toLowerCase();
  const results=data.locations.filter(x=>JSON.stringify(x).toLowerCase().includes(q));
  $("#locationsList").innerHTML=results.length
    ?results.map(x=>entry(tr(x,"name"),tr(x,"region")||t("unknownArea"),tr(x,"description"))).join("")
    :'<div class="empty">'+esc(t("noMatchingLocations"))+'</div>';
}

function renderRates(){
  const results=data.rates;
  $("#ratesList").innerHTML=results.length
    ?results.map(x=>{
      const item=data.items.find(i=>String(i.id)===String(x.item_id));
      const location=data.locations.find(l=>String(l.id)===String(x.location_id));
      const title=item?tr(item,"name"):t("unknownItem");
      const place=location?tr(location,"name"):t("unknownArea");
      const value=x.probability==null?t("unknownRate"):t("storedProbability")+" "+Number(x.probability).toLocaleString(locale());
      return entry(title,place+" · "+value,"");
    }).join("")
    :'<div class="empty">'+esc(t("noRates"))+'</div>';
}

function steamMarkup(source){
  let s=esc(source||"");
  s=s.replace(/\[previewyoutube=&quot;([A-Za-z0-9_-]{6,})[^&]*&quot;\]\[\/previewyoutube\]/gi,
    (_,id)=>'<p class="steam-video"><a href="https://www.youtube.com/watch?v='+id+'" target="_blank" rel="noopener noreferrer">▶ '+esc(t("watchVideo"))+'</a></p>');
  s=s.replace(/\[url=&quot;(https?:\/\/[^&]+?)&quot;\]([\s\S]*?)\[\/url\]/gi,
    (_,url,label)=>'<a href="'+url+'" target="_blank" rel="noopener noreferrer">'+label+'</a>');
  s=s.replace(/\[url=(https?:\/\/[^\]]+)\]([\s\S]*?)\[\/url\]/gi,
    (_,url,label)=>'<a href="'+url+'" target="_blank" rel="noopener noreferrer">'+label+'</a>');
  s=s.replace(/\[b\]([\s\S]*?)\[\/b\]/gi,"<strong>$1</strong>");
  s=s.replace(/\[i\]([\s\S]*?)\[\/i\]/gi,"<em>$1</em>");
  s=s.replace(/\[u\]([\s\S]*?)\[\/u\]/gi,"<u>$1</u>");
  s=s.replace(/\[h[1-6]\]([\s\S]*?)\[\/h[1-6]\]/gi,"<h3>$1</h3>");
  s=s.replace(/\[p\]([\s\S]*?)\[\/p\]/gi,"<p>$1</p>");
  s=s.replace(/\[br\s*\/?\]/gi,"<br>");
  s=s.replace(/\[list\]([\s\S]*?)\[\/list\]/gi,(_,items)=>"<ul>"+items.replace(/\[\*\]([\s\S]*?)(?=\[\*\]|$)/g,"<li>$1</li>")+"</ul>");
  s=s.replace(/\[\/?(?:quote|strike|img|url|p|list|\*)[^\]]*\]/gi,"");
  return s.split(/\n{2,}/).map(part=>part.trim()).filter(Boolean).map(part=>/^<(?:p|h[1-6]|ul|ol|div|blockquote)/i.test(part)?part:"<p>"+part.replace(/\n/g,"<br>")+"</p>").join("");
}
function patchEntry(patch){
  const title=tr(patch,"title")||t("untitledPatch");
  const date=patch.published_at?new Date(patch.published_at).toLocaleString(locale()):"";
  const content=steamMarkup(tr(patch,"content"));
  const source=patch.source_url&&/^https?:\/\//i.test(patch.source_url)
    ?'<a class="patch-source" href="'+esc(patch.source_url)+'" target="_blank" rel="noopener noreferrer">'+esc(t("steamSource"))+'</a>':"";
  return '<article class="patch-entry"><div class="patch-heading"><strong>'+esc(title)+'</strong><span class="meta">'+esc(date)+'</span></div><div class="patch-content">'+content+'</div>'+source+'</article>';
}
function renderPatches(){
  const q=($("#patchSearch")?.value||"").trim().toLocaleLowerCase(locale());
  const patches=[...data.patches].sort((a,b)=>new Date(b.published_at||0)-new Date(a.published_at||0));
  const results=patches.filter(x=>!q||[tr(x,"title"),tr(x,"content"),x.author].join(" ").toLocaleLowerCase(locale()).includes(q));
  $("#patchesList").innerHTML=results.length?results.map(patchEntry).join(""):'<div class="empty">'+esc(t("noPatchResults"))+'</div>';
  $("#latestPatches").innerHTML=patches.slice(0,3).map(x=>entry(tr(x,"title"),x.published_at?new Date(x.published_at).toLocaleDateString(locale()):"")).join("")||t("noPatches");
}

["#itemSearch","#rarityFilter"].forEach(s=>$(s).addEventListener("input",renderItems));
$("#locationSearch").addEventListener("input",renderLocations);
document.addEventListener("rrdb:languagechange",render);\n$("#patchSearch")?.addEventListener("input",renderPatches);

async function init(){
  const c=window.ROB_RUN_CONFIG||{};
  if(c.SUPABASE_URL&&c.SUPABASE_ANON_KEY&&window.supabase){
    db=window.supabase.createClient(c.SUPABASE_URL,c.SUPABASE_ANON_KEY);
    $("#connection").textContent=t("connectedRead");
    for(const table of ["items","locations","loot_rates","patches"]){
      const {data:rows,error}=await db.from(table).select("*").order("created_at",{ascending:false}).limit(3000);
      if(error){
        console.error("ROB RUN DATABASE: lecture impossible pour "+table,error);
        continue;
      }
      data[table==="loot_rates"?"rates":table]=rows||[];
    }
    $("#connection").textContent=t("synced")+new Date().toLocaleString(locale());
  }else{
    $("#connection").textContent=t("localPreview");
  }
  render();
}

init();
if("serviceWorker"in navigator)navigator.serviceWorker.register("./sw.js").catch(()=>{});
