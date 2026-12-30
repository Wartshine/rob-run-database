const $=s=>document.querySelector(s);
let db=null;
let data={items:[],locations:[],rates:[],patches:[]};

const t=k=>window.RRDB_I18N?.t(k)||k;
const locale=()=>window.RRDB_I18N?.getLocale()||"fr-FR";
const tr=(x,k)=>x?.[k+"_"+(window.RRDB_I18N?.getLanguage()||"fr")]||x?.[k]||"";
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;',"'" :"&#39;"}[c]));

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

function renderPatches(){
  const h=data.patches.length
    ?data.patches.map(x=>entry(tr(x,"title"),x.published_at?new Date(x.published_at).toLocaleString(locale()):"",tr(x,"content"))).join("")
    :'<div class="empty">'+esc(t("noPatches"))+'</div>';
  $("#patchesList").innerHTML=h;
  $("#latestPatches").innerHTML=data.patches.slice(0,3)
    .map(x=>entry(tr(x,"title"),x.published_at?new Date(x.published_at).toLocaleDateString(locale()):""))
    .join("")||t("noPatches");
}

["#itemSearch","#rarityFilter"].forEach(s=>$(s).addEventListener("input",renderItems));
$("#locationSearch").addEventListener("input",renderLocations);
document.addEventListener("rrdb:languagechange",render);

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
