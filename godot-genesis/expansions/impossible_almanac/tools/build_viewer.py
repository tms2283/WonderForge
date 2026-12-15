#!/usr/bin/env python3
"""Create completely self-contained, offline story/content explorer HTML."""
from __future__ import annotations
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'data'


def main():
    names=['quests','parts','secrets','npcs','ambient_encounters','system_features','replay_challenges','honors','regions']
    items={name:json.loads((DATA/(name+'.json')).read_text(encoding='utf8')) for name in names}
    embedded=json.dumps(items,ensure_ascii=False,separators=(',',':')).replace('</','<\\/')
    source=r'''<!doctype html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"/>
<meta name="color-scheme" content="dark"><title>WonderForge: The Impossible Almanac — Expansion Atlas</title>
<style>
:root{--ink:#eef7ed;--muted:#a7b7ab;--line:#405448;--teal:#7fe7c1;--gold:#ffd19a;--bg:#0c1719;--panel:#142329;--panel2:#1a2d31;--radius:18px}*{box-sizing:border-box}
body{margin:0;background:radial-gradient(ellipse at 10% -10%,#244f52 0,transparent 46%),radial-gradient(ellipse at 90% 0,#574226 0,transparent 37%),var(--bg);color:var(--ink);font-family:system-ui,-apple-system,Segoe UI,Arial,sans-serif;line-height:1.5}
a{color:var(--teal)}button,input{font:inherit}button{cursor:pointer}button:focus-visible,input:focus-visible{outline:3px solid #f8d38a;outline-offset:3px}
main{max-width:1420px;margin:auto;padding:38px clamp(16px,4vw,54px) 74px}.eyebrow{color:var(--teal);font-size:.75rem;letter-spacing:.2em;font-weight:800;text-transform:uppercase}.topline{display:flex;gap:20px;align-items:center;justify-content:space-between;flex-wrap:wrap}.seal{display:inline-flex;align-items:center;gap:10px;color:var(--gold);border:1px solid #807355;border-radius:100px;padding:7px 13px;font-size:.78rem;background:#55452c43}.brand{font:400 clamp(2.5rem,5.6vw,5.8rem)/.99 Georgia,serif;letter-spacing:-.045em;margin:17px 0 14px;max-width:850px}.brand em{font-weight:400;color:var(--gold)}.lead{color:#c6d2c9;max-width:790px;font-size:1.04rem;margin:0 0 27px}.stats{display:flex;gap:9px;flex-wrap:wrap}.stat{padding:12px 15px;background:#ffffff0a;border:1px solid #ffffff19;border-radius:12px;min-width:106px}.stat strong{display:block;color:var(--gold);font-size:1.55rem}.stat span{font-size:.73rem;color:var(--muted)}
hr{border:0;border-top:1px solid #ffffff25;margin:30px 0}.workspace{display:grid;grid-template-columns:minmax(280px,1.05fr) minmax(350px,.95fr);gap:18px;align-items:start}.bar{display:flex;gap:8px;flex-wrap:wrap;margin:0 0 16px}.bar button,.region-btn{border:1px solid #456057;border-radius:100px;padding:9px 14px;color:#cddad3;background:#17292b;transition:background .15s,color .15s,border .15s}.bar button[aria-selected=true],.region-btn[aria-pressed=true]{color:#132725;background:var(--teal);border-color:var(--teal);font-weight:800}.search{width:100%;background:#14262a;border:1px solid #506761;border-radius:13px;padding:14px 16px;color:var(--ink);margin:0 0 11px}.search::placeholder{color:#8ba298}.regions{display:flex;gap:6px;flex-wrap:wrap;margin:0 0 13px}.region-btn{font-size:.72rem;padding:6px 10px}.count{color:var(--muted);font-size:.8rem;margin:10px 0}.list{display:grid;gap:9px;max-height:72vh;overflow:auto;padding-right:5px}.entry{display:block;width:100%;text-align:left;background:#14262aec;border:1px solid #40554d;border-radius:12px;padding:13px 14px;color:var(--ink)}.entry:hover{background:#1e383c}.entry[aria-current=true]{background:#24403d;border-color:var(--teal)}.entry .minor{display:flex;justify-content:space-between;gap:8px;font-size:.66rem;letter-spacing:.08em;color:var(--teal);text-transform:uppercase}.entry .name{font:400 1.18rem/1.25 Georgia,serif;margin:7px 0}.entry .snippet{font-size:.78rem;color:#b6c5be;line-height:1.5;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}.detail{position:sticky;top:16px;background:linear-gradient(150deg,#20343b 0,#122326 70%);border:1px solid #51635a;border-radius:var(--radius);padding:clamp(19px,3vw,29px);min-height:430px;box-shadow:0 20px 70px #0004}.detail h2{font:400 clamp(1.8rem,3vw,2.75rem)/1.09 Georgia,serif;letter-spacing:-.02em;margin:11px 0}.detail .tag{color:#a0e8c5;font-weight:800;text-transform:uppercase;letter-spacing:.1em;font-size:.72rem}.detail p{color:#d6e3dc}.detail h3{color:var(--gold);font-size:.92rem;margin:21px 0 7px}.detail ul{margin:8px 0;padding-left:21px;color:#d6e3dc}.detail li{margin-bottom:8px}.data-row{padding:11px 0;border-top:1px solid #ffffff20;color:#d5e2d8}.data-row strong{display:block;font-size:.73rem;text-transform:uppercase;letter-spacing:.09em;color:#a8b9af;margin-bottom:4px}.detail .small{color:#9cb0a6;font-size:.77rem}.notice{border:1px solid #7e6c49;background:#56472a29;color:#f2dda9;padding:10px 13px;border-radius:10px;font-size:.77rem;margin-top:19px}.copy{border:1px solid var(--teal);background:transparent;color:var(--teal);padding:8px 12px;border-radius:10px;margin-top:7px}.copy:hover{background:#28554b}.footer{color:#9bac9f;font-size:.78rem;margin-top:35px}.empty{padding:20px;color:var(--muted);border:1px dashed var(--line);border-radius:12px}.skiplink{position:absolute;top:-100px;left:12px;background:#fff;color:#123;padding:12px}.skiplink:focus{top:12px}
@media(max-width:900px){.workspace{grid-template-columns:1fr}.list{max-height:380px}.detail{position:static}.brand{margin-top:14px}main{padding-top:22px}}@media(prefers-reduced-motion:reduce){*{scroll-behavior:auto!important;transition:none!important}}
</style></head><body><a class="skiplink" href="#catalog">Skip to catalog</a><main>
<header><div class="topline"><div class="eyebrow">WonderForge Genesis / Original expansion atlas</div><div class="seal">✦ &nbsp; Specified content · Not yet in the 3D game</div></div>
<h1 class="brand">The <em>Impossible</em><br>Almanac</h1>
<p class="lead">An adventure across six realms where beautiful machines make outrageous predictions—and curiosity is the only dependable compass. Explore the full authored expansion catalog without an Internet connection.</p>
<div class="stats"><div class="stat"><strong>36</strong><span>Quests</span></div><div class="stat"><strong>24</strong><span>New parts</span></div><div class="stat"><strong>36</strong><span>Secrets</span></div><div class="stat"><strong>30</strong><span>World encounters</span></div><div class="stat"><strong>12</strong><span>Maker Games</span></div><div class="stat"><strong>17</strong><span>Characters</span></div></div></header>
<hr><div class="bar" role="tablist" aria-label="Catalog category" id="tabs"></div>
<div class="workspace" id="catalog"><section aria-label="Browse items">
<input id="search" class="search" type="search" placeholder="Search inventions, missions, jokes, characters…" aria-label="Search catalog" autocomplete="off"/>
<div class="regions" id="regions" aria-label="Filter by region"></div><div id="count" class="count" aria-live="polite"></div><div id="items" class="list"></div></section>
<article id="detail" class="detail" aria-live="polite" tabindex="-1"></article></div>
<footer class="footer">Everything here is original, authored proposal content for the real WonderForge Genesis game. The Python authoring simulator is tested, but this viewer does not execute Godot physics or certify Raspberry Pi performance. Preserve each learner’s privacy and independently verify playable implementations.</footer></main>
<script>
const DATA=__DATA__;
const VIEWS=[['quests','Missions','quests'],['parts','Gadgets','parts'],['secrets','Secrets','secrets'],['npcs','Characters','npcs'],['ambient_encounters','Encounters','encounters'],['replay_challenges','Maker Games','challenges'],['system_features','Big Ideas','features'],['honors','Honors','honors']];
const REGION=['All regions','Founders Valley','Sky Citadels','Copperwild','Crystal Deep','Verdant Circuit','Ember Frontier'];
let view='quests',region='All regions',selected=null,search='';
const $=id=>document.getElementById(id);
const esc=s=>String(s??'').replace(/[&<>"']/g,x=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[x]));
const txt=(obj)=>obj.title||obj.name||obj.id;
function description(x){return x.hook||x.mechanic_intent||x.discovery||x.role||x.scenario||x.pitch||x.earned_by||'';}
function activeList(){return DATA[view][VIEWS.find(x=>x[0]===view)[2]]||[];}
function drawTabs(){ $('tabs').innerHTML=VIEWS.map(([key,label])=>`<button type="button" role="tab" aria-selected="${view===key}" data-tab="${key}">${esc(label)}</button>`).join('');
  document.querySelectorAll('[data-tab]').forEach(b=>b.onclick=()=>{view=b.dataset.tab;region='All regions';selected=null;draw();});}
function drawRegions(){let options=REGION; $('regions').innerHTML=options.map(r=>`<button type="button" class="region-btn" aria-pressed="${region===r}" data-region="${esc(r)}">${esc(r)}</button>`).join('');
  document.querySelectorAll('[data-region]').forEach(b=>b.onclick=()=>{region=b.dataset.region;selected=null;drawItems();});}
function section(label,body){return `<h3>${esc(label)}</h3>${body}`;}
function list(items){return '<ul>'+items.map(i=>`<li>${esc(i)}</li>`).join('')+'</ul>';}
function row(label,value){return `<div class="data-row"><strong>${esc(label)}</strong>${esc(value)}</div>`;}
function buildDetail(x){if(!x)return '<div class="tag">Discover the details</div><h2>Choose an entry</h2><p>Every machine and character has a reason to exist. Pick an item to see its gameplay role, measurable result, jokes, alternative paths and production requirements.</p>';
  let html=`<div class="tag">${esc(x.region||x.category||x.id||'Invention')} · ${esc(x.kind||'Original design')}</div><h2>${esc(txt(x))}</h2><p>${esc(description(x))}</p>`;
  if(view==='quests'){
    html+=row('Quest ID',x.id)+row('Quest giver',x.npc_id)+row('Learning',x.learning_goal);
    html+=section('Four physical gameplay stages',list(x.stages.map(s=>`${s.title}: ${s.objective}`)));
    let m=x.stages[2].event;html+=row('Measured acceptance',`${m.metric} ${m.comparison==='lte'?'≤':'≥'} ${m.target} ${m.unit}`);
    html+=section('Two valid solution families',list(x.valid_solution_families));
    html+=row('Fail forward',x.failure_forward)+row('World transformation',x.persistent_world_change)+row('Little joke',x.comedic_detail);
  }else if(view==='parts'){
    html+=row('Prototype behavior',x.mechanic_intent)+row('Mass + envelope',`${x.mass_kg} kg / ${x.dimensions_m.join(' × ')} m`)+row('Socket family',x.sockets[0].family)+row('Physics status',x.modeled_behavior)+row('Design caution',x.physics_caveat)+row('Comic detail',x.humorous_detail);
  }else if(view==='secrets'){
    html+=row('Discovery hook',x.hint_trigger_tag)+row('Optional cosmetic',x.optional_reward)+row('Line',x.line)+row('Guardrail',x.guardrail);
  }else if(view==='npcs'){
    html+=row('Role',x.role)+row('Greeting',x.dialogue.greeting)+row('Hint',x.dialogue.subtle_hint)+row('After success',x.dialogue.completion)+row('Voice direction',x.voice_direction);
  }else if(view==='ambient_encounters'){
    html+=row('Scene',x.scenario)+row('Condition',x.world_condition)+row('Player response',x.player_response_event)+row('Observation goal',x.observation_goal)+row('Comic response',x.playful_response);
  }else if(view==='replay_challenges'){
    html+=row('Measured score',`${x.metric} (${x.unit}) · ${x.score_goal.replaceAll('_',' ')}`)+row('Fair test conditions',x.fixed_test_conditions)+row('Anti-exploit',x.anticheat_and_failure_rule);
  }else if(view==='system_features'){
    html+=row('Integration approach',x.integration_approach)+row('Player experience',x.player_experience)+row('Acceptance gates',x.acceptance_gates);
  }else if(view==='honors'){
    html+=row('Earned by',x.earned_by)+row('Verified event',x.verification_tag)+row('Reward',x.reward_class);
  }
  return html+`<div class="notice">Implementation state: ${esc(x.implementation_status||'CONTENT_SPEC_ONLY')}. This catalog is a design pack, not functioning 3D gameplay.</div><button class="copy" id="copyid" type="button">Copy stable ID</button>`;
}
function drawItems(){let data=activeList().filter(x=>(region==='All regions'||x.region===region)&&JSON.stringify(x).toLowerCase().includes(search.toLowerCase()));
  $('count').textContent=`${data.length} ${VIEWS.find(x=>x[0]===view)[1].toLowerCase()} available`;
  if(!data.some(x=>x.id===selected))selected=data[0]?.id??null;
  $('items').innerHTML=data.length?data.map(x=>`<button class="entry" type="button" data-id="${esc(x.id)}" aria-current="${selected===x.id}"><div class="minor"><span>${esc(x.region||x.category||'Original')}</span><span>${esc(x.kind||'Concept')}</span></div><div class="name">${esc(txt(x))}</div><div class="snippet">${esc(description(x))}</div></button>`).join(''):'<div class="empty">No matches. Try a different search or region.</div>';
  document.querySelectorAll('[data-id]').forEach(b=>b.onclick=()=>{selected=b.dataset.id;drawItems();if(innerWidth<901)$('detail').scrollIntoView({block:'start',behavior:'smooth'});});
  let x=data.find(x=>x.id===selected);$('detail').innerHTML=buildDetail(x);
  let copy=$('copyid');if(copy)copy.onclick=()=>{let v=x.id;let a=document.createElement('textarea');a.value=v;document.body.appendChild(a);a.select();try{document.execCommand('copy');copy.textContent='Copied ID';}catch(e){copy.textContent=v;}a.remove();};
}
function draw(){drawTabs();drawRegions();drawItems()}
$('search').addEventListener('input',e=>{search=e.target.value;selected=null;drawItems();});draw();
</script></body></html>
'''
    html=source.replace('__DATA__',embedded)
    result=ROOT/'Almanac_Explorer.html'
    result.write_text(html,encoding='utf8')
    print('Built offline viewer:',result,'bytes',result.stat().st_size)

if __name__=='__main__':main()
