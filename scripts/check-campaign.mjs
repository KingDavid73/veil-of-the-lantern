// Terrain-only reachability: normal step height, no jumps or actor collisions.
import {generateRoad} from "./road.mjs";
import {readFileSync} from "node:fs";
import assert from "node:assert/strict";
const defs=readFileSync("src/ZMAPINFO","utf8");
assert.match(defs,/episode\s+CMP01\b/);
const names=new Map([...defs.matchAll(/(\d+) = (\w+)/g)].map(m=>[+m[1],m[2]]));
const open={71:0,72:0,73:0,74:0,81:-8,82:0,86:0,88:96,91:0,92:0,110:0,111:0,112:-8,113:0,
  114:12,115:12,116:12,120:12,121:0,122:-8,123:0,131:0,132:0,
  150:0,152:0,171:0,174:0,175:48,181:0,183:0,187:0,188:0,190:0,191:0,
  203:0,204:0,205:0,206:0,209:0,212:0};
for(let i=0;i<10;i++)open[140+i]=16*(i+1);
const maps=new Map();
let starts=[];
function inspect(map,cells,things,lines,vertices){
  const routes=[];
  for(const l of lines.filter(l=>l.includes("special = 74;"))){
    const [a,b]=[...l.matchAll(/v[12] = (\d+)/g)].map(m=>vertices[m[1]].split(",").map(Number));
    const [target,pos]=[...l.matchAll(/arg[01] = (\d+)/g)].map(m=>+m[1]);
    const x=(a[0]+b[0]+b[1]-a[1])/128,y=(a[1]+b[1]+a[0]-b[0])/128;
    routes.push({target:target-100,pos,key:[x,y].join()});
  }
  maps.set(+map.slice(3),{starts,routes});
  const [x,y]=starts[0];
  function flood(active,reverse=false,drained=false){
    const reached=new Set([[x,y].join()]);
    const height=c=>drained && c.tag===88 ? 80 : drained && c.tag===213 ? 128 :
      active ? open[c.tag]??c.height : c.height;
    for(const key of reached){
      const [i,j]=key.split(",").map(Number),c=cells.get(key);
      for(const k of [[i+1,j],[i-1,j],[i,j+1],[i,j-1]]){
        const n=cells.get(k.join());
        if(!n || reached.has(k.join()))continue;
        const [from,to]=reverse?[n,c]:[c,n];
        const lift=active && from.tag===134 && height(to)===128;
        if(height(to)-height(from)>24 && !lift)continue;
        if(Math.min(n.roof,c.roof)-Math.max(height(n),height(c))<56)continue;
        reached.add(k.join());
      }
    }
    return reached;
  }
  const reach=flood(true),closed=flood(false),back=flood(true,true);
  if(map==="CMP08" || map==="CMP19"){
    const shortcut=map==="CMP08"?5:3;
    const crossings=routes.filter(r=>r.pos===shortcut);
    assert.equal(crossings.length,3,map+" missing return crossing");
    for(const {key} of crossings){
      assert(!closed.has(key),map+" premature shortcut "+key);
      assert(reach.has(key),map+" blocked shortcut "+key);
    }
    assert(routes.some(r=>r.pos!==shortcut && closed.has(r.key)),map+" lost original exit");
  }
  const traps=[...reach].filter(k=>!back.has(k));
  assert.equal(traps.length,0,map+" one-way drop "+traps[0]);
  if(map==="CMP22"){
    const covered=flood(true,false,true);
    assert(covered.has("10,38") && covered.has("-4,26"),"Shelter blocks a combat route");
  }
  if(map==="CMP04"){
    const drained=flood(false,false,true),returns=flood(false,true,true);
    assert(drained.has("-3,12") && returns.has("-3,12"),"West trough has no return route");
    assert(!closed.has("-14,9") && reach.has("-14,9"),"Workshop hatch bypass");
  }
  const returnClosed=flood(false,true);
  const stuck=[...closed].filter(k=>!returnClosed.has(k));
  assert.equal(stuck.length,0,map+" trapped before unlock "+stuck[0]);
  const locks={2:[4,5,6],6:[9,10],10:[13,14],11:[13],12:[13],14:[17],18:[19,20],20:[21],21:[22]};
  for(const target of locks[+map.slice(3)]??[]){
    assert(!routes.some(r=>r.target===target && closed.has(r.key)),map+" bypass to "+target);
  }
  for(const target of new Set(routes.map(r=>r.target))){
    assert(routes.some(r=>r.target===target && reach.has(r.key)),map+" unreachable exit "+target);
  }
  const wad=readFileSync("src/maps/"+map+".wad");
  const directory=wad.readUInt32LE(8);
  const offset=wad.readUInt32LE(directory+16);
  const text=wad.toString("ascii",offset,offset+wad.readUInt32LE(directory+20));
  assert.equal((text.match(/special = 74;/g)||[]).length,routes.length,map);
  if(map==="CMP01"){
    const spans=lines.filter(l=>l.includes("arg0 = 71;"));
    assert.equal(spans.length,10);
    assert(spans.every(l=>l.includes("special = 37;") && l.includes("arg2 = 0;")),
      "Bridge triggers must move to grade, never raise by a relative amount");
  }
  for(const m of text.matchAll(/thing\s*\{([^}]+)\}/g)){
    const fields=Object.fromEntries([...m[1].matchAll(/(\w+) = (-?\d+)/g)].map(v=>[v[1],Number(v[2])]));
    const {type,x,y}=fields;
    if(type!==1 && type!==30030 && type<30300)continue;
    const key=[Math.round(x/64),Math.round(y/64)].join();
    if(["VillageBarrels","FlourSacks","RedSail","QuayBollard","WharfCrane","HarborBeacon","BrokenHalo","FreightCar","ThornBearer","GrainStack"].includes(names.get(type)))continue;
    assert(reach.has(key),map+" unreachable "+(names.get(type)||type)+" "+key);
    if(["KeeperEcho","ClayImpression","ShrineClamp","GunContact","OathDesk","LastRail","WatchBell"].includes(names.get(type)))
      assert(!closed.has(key),map+" bypass to "+names.get(type));
  }
  starts=[];
}
generateRoad({src:"src",inspect,writePng(){},mapWad(){},sectorFields(){return "";},
 playerStart(x,y,angle,pos=0){starts[pos]=[x/64,y/64];return "";},controllerThing(){return "";},enemyThing(){return "";}});
assert.equal(maps.size,22);
for(const [id,{routes}] of maps)for(const {target,pos} of routes)
  assert(maps.get(target)?.starts[pos],id+" missing arrival "+target+":"+pos);
console.log("Checked 22 maps and their exit destinations.");
