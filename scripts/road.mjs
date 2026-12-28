import { coast } from "./coast.mjs";
import { storm } from "./storm.mjs";
import { plain } from "./ash.mjs";
import { still } from "./still.mjs";
import { threshold } from "./threshold.mjs";
const regions={...coast,...storm,...plain,...still,...threshold};
import path from "node:path";
import { village } from "./village.mjs";
import { orchard } from "./orchard.mjs";
import { mill } from "./mill.mjs";
import { grove } from "./grove.mjs";

export function generateRoad({ src, writePng, mapWad, playerStart, controllerThing, enemyThing, sectorFields, inspect }) {
  let seed = 171;
  const random = () => (seed = seed * 16807 % 2147483647) / 2147483647;
  const tint = (rgb, d) => rgb.map(v => Math.max(0, Math.min(255, v+d)));
  for (const [name, rgb] of Object.entries({
    VRWOOD:[105,66,38], VRWATR:[73,139,153],
  })) {
    writePng(path.join(src, "textures", name+".png"),128,128,(x,y)=>{
      const wood = name==="VRWOOD";
      const grain = wood ? (y%16<2 ? -30 : 9*Math.sin(y*5+x*.08)) :
        6*Math.sin(x*Math.PI/16+Math.cos(y*Math.PI/8))+5*Math.cos(y*Math.PI/16);
      return tint(rgb, grain + random()*30-15);
    });
  }

  // Keep the trunk road clear. Forest paths cross, divide and meet again.
  const routes=[
    [[-1,24],[-8,26],[-14,31],[-18,39],[-13,47],[-6,49],[-1,51]],
    [[-1,8],[-9,12],[-16,11],[-21,21],[-14,31]],
    [[-8,26],[-6,29],[-1,29]],
    [[1,14],[9,18],[18,17],[21,24],[14,28],[10,30]],
    [[1,22],[6,22],[9,18]],
    [[6,22],[10,23],[10,30]],
    [[-17,44],[-9,48],[-1,51]],
    [[-12,53],[-6,53],[-1,51]],
  ];
  function distance(i,j,points){
    return Math.min(...points.slice(1).map(([x,y],k)=>{
      const [a,b]=points[k], dx=x-a, dy=y-b;
      const t=Math.max(0,Math.min(1,((i-a)*dx+(j-b)*dy)/(dx*dx+dy*dy)));
      return Math.hypot(i-a-t*dx,j-b-t*dy);
    }));
  }
  let things=playerStart(0,0,90)+playerStart(0,54*64,270,1);
  function place(i,j,type){
    const thing=controllerThing(Math.round(i*64),Math.round(j*64),30200+type);
    const scale=(.74+random()*.54).toFixed(2);
    things+=type<=3 ? thing.replace("{", "{\n\tscalex = "+scale+"; scaley = "+scale+";") : thing;
  }
  place(-2.7,1,6); place(2,-1.5,6); place(-1.65,1.9,7);
  place(-1.75,24,4); place(0,56,8);
  place(-13,57,10); place(10,31,0);
  const cells=new Map(), sectors=[], ids=new Map();
  let skyHeight=512, coastal=false, palette=null;
  function tile(i,j,height,flat,light=196,wall="VRBANK",roof=512,tag=0){
    const key=[height,flat,light,wall,roof,tag].join();
    if(!ids.has(key)){
      ids.set(key,sectors.length);
      sectors.push("sector {\n"+sectorFields({heightfloor:height,heightceiling:roof===512?skyHeight:roof,id:tag,
        texturefloor:palette?.floors[flat] ?? flat,
        textureceiling:roof===512 || wall==="HEDGE"?"F_SKY1":coastal?"HPLANK":palette?.ceiling ?? "STNFLOOR",lightlevel:light})+"\n}");
    }
    cells.set(i+","+j,{id:ids.get(key),wall,roof,height,tag});
  }
  for(let j=-8;j<=63;j++) for(let i=-29;i<=29;i++){
    const x=Math.abs(i);
    const trail=Math.min(...routes.map(r=>distance(i,j,r)));
    const edge=Math.min(26-x+2*Math.sin(j*.32+i*.18),j+5+Math.cos(i),58-j);
    const drift=j+Math.sin(i*.54)*2+Math.sin(j*.61+i)*1.3;
    const ground=drift<19?"VRMOSS":drift<37?"VRLEAF":"VRASH";
    const light=drift<19?222:drift<37?202:180;
    const shoulder=x===2 && j>=0 && j<=56;
    const clearing=Math.hypot(i-10,j-31)<4;
    const lookout=i>=-16 && i<=-10 && j>=47;
    // Broad contours, with steeper rock outcrops separating the outside loops.
    const swell=Math.sin(i*.42+j*.18)+Math.cos(j*.38-i*.17);
    const ridge=Math.min(108,Math.max(0,-i-4)*9)*Math.max(0,Math.min(1,(j-20)/12));
    const rise=Math.min(1,Math.max(0,(x-2)/5));
    const height=8*Math.round((ridge+rise*(10+7*swell))/8);
    const rock=trail>1.8 && [[-14,21,3],[-12,38,2.8],[14,24,3],[16,38,3.5]]
      .some(([a,b,r])=>Math.hypot(i-a,j-b)<r);
    const rim=edge<0;
    const h=clearing?8:height+(rock?64:rim?80:0);
    const floor=x<=1?"VRDIRT":shoulder?(i<0?"VL":"VE")+ground.slice(2):
      trail<.93?"VRPATH":ground;
    tile(i,j,h,floor,light-(rim||rock?28:0),rock?"STNWALL":"VRBANK");
    if((j>=32 && j<=38) || (i>=-21 && i<=-4 && j>=24 && j<=53) ||
       (i>=2 && i<=9 && j>=22 && j<=33) || (x<=3 && j>=39 && j<=42)) continue;
    if(x<3 || trail<1.4 || clearing || lookout || (j<4 && x<6) ||
       (i===-3 && j>=20 && j<=23) || (j===43 && i<=4 && i>=2)) continue;
    const density=rim ? .45:.18+.10*Math.sin(i*.63+j*.34)+.08*Math.cos(j*.59);
    const px=i+random()*.7-.35, py=j+random()*.7-.35;
    if(random()<density){
      const age=drift+random()*12-6;
      place(px,py,age<18?0:age<33?1:age<46?2:3);
    } else if(!rim && drift<26 && random()<.18) place(px,py,9);
  }
  for(let j=20;j<=23;j++) tile(-3,j,40,"HPLANK",190,"HPLANK");
  for(let i=9;i<=12;i++) tile(i,31,24,i===10?"VRMOSS":"MWATER",218,"HPLANK");
  for(let i=-2;i<=2;i++) tile(i,59,112,"HPLANK",190,"HPLANK");

  // The stream cuts the full map width. Its shallow south stair is also
  // the recovery route for anyone who drops off the broken road.
  function area(x1,y1,x2,y2,h,flat,light=196,wall="STNWALL",roof=512,tag=0){
    for(let i=x1;i<=x2;i++) for(let j=y1;j<=y2;j++) tile(i,j,h,flat,light,wall,roof,tag);
  }
  const stone="STNFLOOR";
  area(-29,32,29,38,-144,"VRPATH",166,"VRBANK");
  // A fallen bank closes the isolated west pocket behind the tollhouse.
  area(-29,32,-21,38,256,stone,155,"VRBANK");
  area(16,32,29,38,-144,"MWATER",150);
  area(-2,39,2,45,0,"VRDIRT");
  area(-2,39,2,43,0,"HPLANK",208);
  for(let n=0;n<=9;n++) area(5,24+n,7,24+n,-16*n,stone);
  area(4,24,4,31,48,"VRLEAF",180,"VRBANK");
  area(8,24,8,31,56,"VRLEAF",180,"VRBANK");
  area(-8,34,6,35,-144,"VPAVING",194);
  area(-1,32,1,38,-144,"HPLANK",195,"HPLANK",512,71);
  area(2,21,7,23,0,"VRPATH");
  area(2,25,3,31,0,"VRLEAF");
  place(2.25,22,4);
  place(6.9,24,11); place(5.1,32,11);
  place(-2,31,12); place(2.8,30,4);

  // A broken outer court, then a dogleg stair to the west gallery.
  area(-20,26,-9,31,64,stone);
  area(-20,26,-20,40,288,stone);
  area(-19,32,-16,40,160,"HPLANK",212);
  area(-19,32,-19,34,244,stone);
  area(-16,32,-16,33,300,stone);
  area(-16,36,-16,37,208,stone);
  area(-19,37,-19,40,320,stone);
  area(-19,26,-16,26,176,stone);
  area(-13,26,-12,27,240,stone);
  area(-10,26,-9,28,208,stone);
  area(-16,28,-16,31,208,stone);
  for(let n=0;n<6;n++) area(-11-n,29,-11-n,30,64+16*n,stone);
  area(-18,28,-17,31,160,stone);
  area(-15,28,-12,28,192,stone);
  area(-15,31,-12,31,200,stone);
  area(-11,31,-9,31,128,stone);
  for(let n=0;n<5;n++) area(-8+n,28,-8+n,30,64-16*n,"VRPATH");
  area(-15,24,-14,25,48,"VRPATH");
  area(-19,41,-16,43,144,stone);
  area(-18,44,-16,45,128,stone);
  area(-4,28,-2,30,0,"VRPATH");
  place(-10,27,12); place(-11,29,11); place(-17,32,11);
  things+=controllerThing(-17*64,34*64,30030);
  place(-18,36,5); place(-19,42,12);

  // Buried shipping vault. Stone above the low entrance frames a lantern.
  // Solid piers separate the two aisles. The far stair emerges north.
  area(-15,32,-9,39,248,stone);
  area(-15,33,-11,37,-144,stone,148,"STNWALL",-16);
  area(-10,34,-9,35,-144,stone,182,"STNWALL",-40);
  area(-13,35,-13,35,200,stone);
  area(-14,38,-12,39,-144,stone,168,"STNWALL",-16);
  area(-15,40,-11,51,232,stone);
  for(let n=0;n<12;n++){
    const h=-144+20*(n+1);
    area(-14,40+n,-12,40+n,h,stone,164+n*5,"STNWALL",n<6?h+104:512);
  }
  area(-15,52,-11,53,96,stone);
  area(-15,49,-15,51,128,stone);
  area(-11,49,-11,51,128,stone);
  place(-8,34,11); place(-15,36,11); place(-12,38,11);
  // From the broken road, see the same cloth at both ends of the wash.
  place(-6,35,4); place(-1.8,34,11);
  area(-8,35,-2,35,-144,"VPAVING",225);
  place(-14,44,11); place(-12,50,11); place(-15,33,12);
  place(1.8,40,11); place(-1.8,40,11);

  area(-1,57,1,58,0,"VPAVING",214);
  for(const x of [-2,2]) area(x,56,x,58,176,"VROOFS",190,"STNWALL");
  emit("CMP01");
  cells.clear();
  sectors.length=0;
  ids.clear();
  things=playerStart(0,0,90)+playerStart(-17*64,14*64,0,2)+playerStart(18*64,14*64,180,3);
  things+=playerStart(11*64,25*64,180,4)+playerStart(0,28*64,270,5);
  skyHeight=224;
  village(area,(x,y,type)=>{ things+=controllerThing(Math.round(x*64),Math.round(y*64),type); });
  emit("CMP02");
  cells.clear();
  sectors.length=0;
  ids.clear();
  things=playerStart(19*64,0,180);
  skyHeight=256;
  orchard(area,(x,y,type)=>{ things+=controllerThing(Math.round(x*64),Math.round(y*64),type); });
  emit("CMP03");
  cells.clear();
  sectors.length=0;
  ids.clear();
  things=playerStart(-13*64,0,0);
  mill(area,(x,y,type)=>{ things+=enemyThing(Math.round(x*64),Math.round(y*64),180,type); });
  emit("CMP04");
  cells.clear();
  sectors.length=0;
  ids.clear();
  things=playerStart(-15*64,-11*64,0);
  skyHeight=360;
  grove(area,(x,y,type)=>{ things+=enemyThing(Math.round(x*64),Math.round(y*64),270,type); });
  emit("CMP05");

  for(const [map,layout] of Object.entries(regions)){
    cells.clear(); sectors.length=0; ids.clear();
    coastal=!!coast[map];
    // Preserve the brass signal floors used by timed events and the watch.
    palette=storm[map] ? {
      walls:{STNWALL:"MTROCK",HSTONE:"MTBLOCK",HBRASS:"MTMETAL"},
      floors:{STNFLOOR:"MTPAVE"}, ceiling:"MTBLOCK"
    } : plain[map] ? {
      walls:{STNWALL:"ASROCK",HSTONE:"ASBLOCK",HBRASS:"ASMETAL"},
      floors:{HCOBBLE:"ASPAVE",HSTONE:"ASBLOCK"}, ceiling:"ASBLOCK"
    } : still[map] ? {
      walls:{STNWALL:"RFBLOCK",HSTONE:"RFROCK",HSLATE:"RFROCK",HBRASS:"RFMETAL"},
      floors:{VPAVING:"RFPAVE",HBRASS:"RFROCK"}, ceiling:"RFBLOCK"
    } : threshold[map] ? {
      walls:{STNWALL:"VLROCK",HSTONE:"VLBLOCK",HBRASS:"VLMETAL"},
      floors:{STNFLOOR:"VLPAVE"}, ceiling:"VLBLOCK"
    } : null;
    skyHeight=map==="CMP18"?212:map==="CMP20"?262:544;
    things=layout.starts.map(([x,y,angle,pos])=>playerStart(x*64,y*64,angle,pos)).join("");
    layout.draw(area,(x,y,type)=>{ things+=enemyThing(Math.round(x*64),Math.round(y*64),180,type); });
    emit(map);
  }

  function emit(map){
  // A zero-clearance sky sector creates a solid parapet, not a tall box.
  if(storm[map] || plain[map] || still[map] || threshold[map]){
    const rim=new Map();
    for(const [key,cell] of cells){
      if(cell.roof!==512)continue;
      const [x,y]=key.split(",").map(Number);
      for(const [dx,dy] of [[0,1],[0,-1],[1,0],[-1,0]]){
        const edge=[x+dx,y+dy].join();
        if(!cells.has(edge))rim.set(edge,Math.max(rim.get(edge)??-100,cell.height+24));
      }
    }
    for(const [edge,h] of rim){
      const [x,y]=edge.split(",").map(Number);
      tile(x,y,h,"VRASH",175,"HEDGE",h);
    }
  }
  // Discard terrain sectors fully replaced by the ruins.
  const used = new Map();
  for (const cell of cells.values()) {
    if (!used.has(cell.id)) used.set(cell.id, used.size);
    cell.id = used.get(cell.id);
  }
  const finalSectors = [...used.keys()].map(id => sectors[id]);

  // Emit each shared edge once, with its front sector on the right.
  const vertices=new Map(), lines=[], sides=[];
  function vertex(x,y){
    const key=x+","+y;
    if(!vertices.has(key)) vertices.set(key,vertices.size);
    return vertices.get(key);
  }
  function side(cell,other,offset){
    const face=name=>palette?.walls[name] ?? name;
    const cap=still[map]?"HSLATE":coast[map]?"HSTONE":map==="CMP04"?"MGATE":map==="CMP02" && other && other.roof<=122 ? "VROOFS":"STNWALL";
    const tex=other?'offsetx = '+offset+'; texturetop = "'+face(cap)+'"; texturebottom = "'+face(other.wall==="HEDGE"?"HSTONE":other.wall)+'";':
      'offsetx = '+offset+'; texturemiddle = "'+face(coast[map]?"HSTONE":map==="CMP04"?"MMASON":"STNWALL")+'";';
    return sides.push("sidedef { sector = "+cell.id+"; "+tex+" }")-1;
  }
  for(const [key,cell] of cells){
    const [i,j]=key.split(",").map(Number);
    for(const [dx,dy] of [[1,0],[0,1],[-1,0],[0,-1]]){
      const next=cells.get((i+dx)+","+(j+dy));
      const fence=map==="CMP03" && ((dy===1 && (j===2 || j===-3)) ||
        (dx===1 && (i===9 || i===-12)));
      const link=regions[map]?.exit(i,j,dx,dy) ??
        (map==="CMP02" && dy===1 && j===34 && i>=-1 && i<=2 ? [106,0,false] : null);
      const crossing=map==="CMP01" && dy===1 && (j===43 || j===52) && Math.abs(i)<=2;
      if(next && ((next.id===cell.id && !fence && !link && !crossing) || dx+dy<0)) continue;
      const x=i*64+32*dx, y=j*64+32*dy;
      const a=vertex(x-32*dy,y+32*dx), b=vertex(x+32*dy,y-32*dx);
      const offset=regions[map] ? (((dx?j:i)%2+2)%2)*64 : map==="CMP02" || map==="CMP04" ? Math.abs((dx?j:i)%2)*64 : 0;
      const front=side(cell,next,offset);
      const flags=next?"twosided = true; sideback = "+side(next,cell,offset)+";":"blocking = true;";
      // Both crossing strips can fire. Floor_MoveToValue always stops at road grade.
      const bridge=crossing ? "special = 37; arg0 = 71; arg1 = 96; arg2 = 0; playercross = true;" : "";
      const toRoad=map==="CMP02" && dy===1 && j===-3 && Math.abs(i)<=1;
      const toOrchard=map==="CMP02" && dx===1 && i===-20 && Math.abs(j-14)<=1;
      const fromRoad=map==="CMP01" && dy===1 && j===56 && Math.abs(i)<=1;
      const fromOrchard=map==="CMP03" && dx===1 && i===20 && Math.abs(j)<=1;
      const toMill=map==="CMP02" && dx===1 && i===21 && Math.abs(j-14)<=1;
      const fromMill=map==="CMP04" && dx===1 && i===-15 && Math.abs(j)<=1;
      const toGrove=map==="CMP02" && dx===1 && i===17 && Math.abs(j-25)<=1;
      const fromGrove=map==="CMP05" && dx===1 && i===-17 && Math.abs(j+11)<=1;
      const reverse=link?link[2]:toRoad || toOrchard || fromMill || fromGrove;
      const target=link?link[0]:toRoad?101:toOrchard?103:toMill?104:toGrove?105:
        fromRoad||fromOrchard||fromMill||fromGrove?102:0;
      const position=link?link[1]:toRoad?1:fromOrchard?2:fromMill?3:fromGrove?4:0;
      const exit=target ? `special = 74; arg0 = ${target}; arg1 = ${position}; playercross = true; repeatspecial = true;` :
        fence ? "blockmonsters = true;" : "";
      lines.push(`linedef { v1 = ${reverse?b:a}; v2 = ${reverse?a:b}; sidefront = ${reverse?front+1:front}; ${reverse?"twosided = true; sideback = "+front+";":flags} ${bridge} ${exit} }`);
    }
  }
  inspect?.(map,cells,things,lines,[...vertices.keys()]);
  const points=[...vertices.keys()].map(k=>{
    const [x,y]=k.split(",");
    return `vertex { x = ${x}.0; y = ${y}.0; }`;
  });
  mapWad(map,['namespace = "zdoom";',things,...points,...lines,...sides,...finalSectors].join("\n"));
  }
}
