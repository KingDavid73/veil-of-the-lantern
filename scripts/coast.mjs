// Exits name the last tile before the crossing, then destination, start and facing.
const stone="HSTONE", timber="HPLANK", water="HTIDE", quay="HCOBBLE";
// A closed strip of sky drops the horizon to the water without opening the map.
function horizon(a,x,y,u,v,h){
  for(const i of [x,u])a(i,y,i,v,h,water,145,"HEDGE",h);
  for(const j of [y,v])a(x,j,u,j,h,water,145,"HEDGE",h);
}

function house(a,x,y,w,d,h){
  const r=x+w-1,n=y+d-1;
  a(x,y,r,n,h,"HSLATE",210,"HFRONT");
  for(const i of [x,r])for(const j of [y,n])a(i,j,i,j,h,"HSLATE",174,"HPLANK");
  for(let i=1;i<=Math.floor((w-1)/2);i++)
    a(x+i,y+1,r-i,n-1,h+i*26,"HSLATE",155,"HSLATE");
  a(r-1,n-1,r-1,n-1,h+102,stone,163,stone);
}
function harbor(a,p){
  const deck=(x,y,u,v,h=0,f=quay,l=193,tag=0,roof=512)=>a(x,y,u,v,h,f,l,f===timber?timber:stone,roof,tag);
  const lamp=(x,y)=>p(x,y,30726);
  const post=(x,y,h=28)=>deck(x,y,x,y,h,timber,165);
  const stair=(x,y,n,start,step)=>{for(let k=0;k<n;k++)deck(x,y+k,x+2,y+k,start+k*step,stone,188+k*5);};
  return {deck,lamp,post,stair};
}

function court(a,p){
  const {deck,lamp,post,stair}=harbor(a,p);
  deck(-32,-12,32,43,-42,water,172);
  horizon(a,-32,-12,32,43,-42);
  deck(-12,3,13,16,-21,stone);
  deck(-11,4,12,15);
  deck(-3,-4,3,5,0,timber);
  deck(-2,2,6,6);
  // The old sea gate seals the road behind the player.
  for(const x of [-9,4])house(a,x,-5,6,5,156);
  deck(-3,-6,3,-5,156,stone);
  // Netmakers' lane and a sheltered auction floor with an open central aisle.
  deck(-20,4,-11,15,-12,timber,189);
  house(a,-21,2,6,5,128);
  house(a,-15,0,5,6,186);
  house(a,-11,-1,5,4,128);
  house(a,-20,13,5,5,184);
  house(a,-15,14,5,4,134);
  deck(-15,7,-11,12,0,timber,166);
  house(a,-15,4,5,3,140);
  for(const x of [-15,-11])for(const y of [7,12])p(x,y,30726);
  p(-13,8,30723); p(-12,10,30719); p(-14,11,30724);
  p(-16,9,30725); p(-10,7,30722);
  // Shipwrights' yard on the low side of the pump.
  deck(4,0,15,4,0,timber,194);
  house(a,10,-3,6,6,136);
  house(a,16,0,5,5,188);
  p(9,3,30722);p(7,3,30724); p(14,4,30302);
  for(const [x,y] of [[-7,-3],[12,-7],[-25,4],[-16,21],[9,23],[23,14],[3,35],[-24,26]])p(x,y,30720);
  p(-24,15,30721);p(22,7,30721);
  for(const [x,y] of [[-2,2],[2,2],[-4,15],[4,15],[6,1],[-12,13],[12,4]])p(x,y,30725);
  for(const x of [-2,2])deck(x,-1,x,1,4,timber,222);
  for(const x of [-3,3]){post(x,-2,124);lamp(x,1);}
  p(-2,6,30700); p(5,17,30720);
  p(1,4,31125);
  p(4,6,30724); p(-7,6,30723); p(-5.7,7,30719);
  deck(-10,10,-5,15,16,timber);
  house(a,-10,9,5,3,128);
  p(-4,4,30724);
  p(-8,13,30701); p(-10,14,30724); lamp(-5,10);
  // The service stair under the east parapet and the high registry walk.
  for(let k=1;k<=3;k++)deck(11+k,6,11+k,8,-16*k,stone,172);
  deck(15,6,20,8,-48,stone,163);
  deck(12,5,20,5,132,stone); deck(12,9,20,9,132,stone);
  for(const y of [5,9])a(12,y,15,y,154,"HSLATE",211,"HBRASS");
  house(a,16,10,6,6,208);
  a(20,6,21,8,142,"HSLATE",192,"HBRASS");
  house(a,11,11,5,5,128);
  p(13,8,30502); lamp(11,6); lamp(18,8);
  stair(7,12,6,16,16);
  p(9,12,30204); p(9,17,30204);
  deck(7,18,20,20,96,timber,215);
  deck(16,18,20,20,96,timber,195);
  house(a,16,15,5,3,224);
  for(const x of [8,13,18]){post(x,21,205);if(x!==8)post(x,17,205);lamp(x,20);}
  p(11,18,30702); lamp(6,12);
  house(a,15,21,6,5,224);
  p(10,14,30306);
  house(a,6,0,4,3,128);
  // Beacon beside the landing. Water is walkable but the temple sill is high.
  deck(-11,17,-5,23,32,stone,191);
  deck(-10,18,-6,22,116,stone,198);
  deck(-9,19,-7,21,302,stone,216);
  p(-6,18,30722);
  p(-8,20,30703);
  for(const x of [-3,3])for(let y=16;y<28;y+=3)post(x,y);
  deck(-2,16,2,23,-42,timber,183,110);
  p(-2,15,30725);
  // Until the float rises, the last sill is above jump height.
  deck(-2,24,2,29,20,stone,178);
  a(-2,29,2,30,168,"HSLATE",220,"HGLASS");
  a(-1,29,1,30,222,"HSLATE",177,"HSLATE");
  a(0,29,0,30,260,"HSLATE",180,"HSLATE");
  p(0,29,30207);
  deck(-2,25,2,25,144,timber,188,111);
  p(0,24,30704);
  for(const x of [-3,3])deck(x,24,x,29,198,stone);
  for(const x of [-6,3]){
    a(x,25,x+3,29,156,"HSLATE",231,"HGLASS");
    a(x+1,26,x+2,28,228,"HSLATE",183,"HSLATE");
  }
  lamp(2,26);
  // West road through the old berth. Stone shoulders prevent a water bypass.
  deck(-19,9,-16,11,-8,timber);
  p(-18,11,30705);
  for(const y of [8,12])deck(-28,y,-20,y,196,stone);
  deck(-28,9,-20,11,0,stone,185);
  deck(-20,9,-20,11,148,"HBRASS",183,123,148);
  deck(-28,9,-28,11,148,stone,185,0,148);
  p(-19,9,30727); lamp(-19,11);
  for(let k=0;k<4;k++)deck(-21-k,9,-21-k,11,16*(k+1),stone,185+k*12);
  deck(-27,9,-25,11,64,stone,222);
  deck(6,24,12,28,-21,stone); p(10,26,30404);
  lamp(-2,15);lamp(2,15);
  for(const [x,y,h] of [[-28,18,154],[-20,28,224],[-12,31,136],[7,30,178],[21,26,244],[22,-5,166]])
    house(a,x,y,6,5,h);
}

function pump(a,p){
  const {deck,lamp,post,stair}=harbor(a,p);
  deck(-14,-2,-8,2,0,timber,172,0,112);
  deck(-8,-9,10,12,0,stone,170,0,252);
  for(const y of [-9,12])a(-8,y,10,y,252,stone,201,"HBRASS",252);
  for(const x of [-8,10])for(const y of [-6,3,8])
    a(x,y,x,y+1,252,stone,185,"HBRASS",252);
  deck(-5,-6,6,7,-8,water,188,112,252);
  deck(-5,-5,-3,6,-96,stone,166,0,252);
  stair(-5,-5,6,0,-16);
  deck(-2,1,1,4,-96,timber,223,122,252);
  // A fixed maintenance ledge connects the lowered float to the stair foot.
  deck(-3,0,-3,2,-80,stone,185,0,252);
  p(0,3,30707); p(3,4,30502);
  p(-6,-2,30706);lamp(-7,-2);lamp(-5,-5);
  p(8,6,30708); lamp(9,6);
  // Chain bed on the far rim catches light when the float breaks free.
  deck(1,8,7,8,0,"HBRASS",158,124,252);
  deck(7,6,7,7,0,"HBRASS",158,124,252);
  p(6,9,31127);
  for(const x of [-7,8])for(const y of [-7,10])post(x,y,252);
  deck(-1,9,3,9,16,timber);p(0,9,30302);
  // Side vestry with a stair back to the upper gallery.
  deck(11,-5,18,5,-96,quay,139,0,116);
  stair(11,0,6,-80,16);
  deck(11,6,13,7); deck(7,-4,10,-2,-96,stone,145,0,88);
  for(const y of [-3,0,3])deck(15,y,17,y,-58,timber);
  a(18,-5,18,5,116,stone,232,"HGLASS",116);
  p(17,4,30404);p(14,-3,30400); lamp(11,-3);
}

function archive(a,p){
  const {deck,lamp,post,stair}=harbor(a,p);
  deck(-14,-1,-5,1,0,timber,178,0,120);
  deck(-5,-8,11,9,0,timber,197,0,196);
  p(-3,1,30702); lamp(-4,1);
  for(const x of [-3,1,5]){
    for(const y of [-6,3])a(x,y,x+1,y+3,128,timber,188,"HBOOKS",196);
    lamp(x,2);
  }
  deck(8,-6,10,6,16,stone,218,0,196);
  p(9,0,30709);p(9,-4,30710);p(9,4,30710);
  p(3,5,31104);p(7,-5,31104);p(3,-6,30404);
  // Keep the records wall continuous on both sides of the shutter.
  for(const y of [-8,2])a(11,y,11,y+6,196,stone,170,"HBOOKS",196);
  deck(11,-1,11,1,144,timber,160,113,144);
  deck(12,-5,16,6,16,quay,237);
  deck(17,-8,30,10,-36,water);
  a(30,-8,30,10,-36,water,145,"HEDGE",-36);
  p(23,3,30720);p(14,4,30722);p(15,1,30725);
  // The shutter behind the mount reveals a short crossing to the quay.
  for(let x=16;x<=20;x++)deck(x,-1,x,1,12-8*(x-16),timber,209);
  lamp(17,-1);lamp(17,1);p(21,0,30721);
  for(const y of [-8,9])a(-5,y,10,y,196,timber,200,"HBOOKS",196);
  deck(-1,9,1,9,0,timber,192,0,152);
  deck(16,-6,16,-6,16,stone);
  for(let i=0;i<3;i++)deck(17+i,-6,17+i,-5,-16*i,stone);
  for(const y of [-4,4])post(19,y,18);
  stair(-1,10,4,16,16);deck(-5,14,4,17,64,timber,152,0,168);
  p(3,16,30711);p(-4,15,30404);lamp(2,16);
}

function sanctuary(a,p){
  const {deck,lamp,post,stair}=harbor(a,p);
  deck(-2,-6,2,1,0,timber);
  deck(-10,0,10,11,0,stone,168,0,224);
  deck(-7,7,7,10,12,timber,207,0,224);
  for(const x of [-5,0,5])deck(x-1,8,x+1,9,12,timber,183,0,118);
  p(0,2,30712);
  for(const x of [-10,10])for(const y of [0,6])
    a(x,y,x,y+4,224,stone,245,"HGLASS",224);
  deck(10,2,10,5,0,stone,181,0,224);
  for(const x of [-6,6])for(const y of [2,4])deck(x-1,y,x+1,y,34,timber,161,0,224);
  for(const [i,x] of [-5,0,5].entries()){
    p(x,8,30713+i);
    deck(x,6,x,7,12,timber,171,125+i,224);
    deck(x-1,10,x+1,10,112,"MGATE",150,114+i,224);
    deck(x-1,11,x+1,11,12,water,120,117+i,224);
    lamp(x-1,7);
  }
  for(const x of [-8,8])for(const y of [2,6])a(x,y,x,y,224,stone,160,stone,224);
  deck(-8,12,8,33,-36,water,157);
  a(-8,33,8,33,-36,water,146,"HEDGE",-36);
  p(-6,26,30720);p(6,29,30720);
  deck(-2,12,2,20,-28,timber,134,120);
  for(const x of [-7,7])deck(x,12,x,14,-12,stone,203);
  p(0,18,30718);
  for(const x of [-4,4])for(const y of [14,17,20])post(x,y);
  deck(11,2,11,5,158,timber,168,121,158);
  deck(1,5,10,5,0,stone,168,128,224);
  deck(12,1,24,14,0,quay,176);
  stair(16,5,4,16,16); deck(15,9,20,12,64,stone,213);
  deck(18,10,18,10,155,timber);
  p(18,11,30716);p(18,9,30207);
  deck(17,9,17,12,64,"HBRASS",207);
  deck(18,12,18,12,64,"HBRASS",207);
  lamp(19,12);
  a(15,14,21,14,208,"HSLATE",233,"HGLASS");
  deck(21,5,22,9,96,timber);deck(13,6,14,8,96,timber);
  p(23,12,30500);p(16,3,30717);p(13,2,30404);
  lamp(12,4); lamp(20,12);
}

export const coast={
  CMP06:{draw:court,starts:[[0,0,90],[16,7,180,1],[16,19,180,2],[0,26,270,3],[-24,10,0,4],[0,13,90,5]],
    exit(x,y,dx,dy){
      if(dx===1 && x===-26 && y>=9 && y<=11)return [110,0,true];
      if(dy===1 && y===-3 && Math.abs(x)<=3)return [102,5,true];
      if(dx===1 && x===18 && y>=6 && y<=8)return [107,0,false];
      if(dx===1 && x===18 && y>=18 && y<=20)return [108,0,false];
      if(dy===1 && y===27 && Math.abs(x)<=2)return [109,0,false];
    }},
  CMP07:{draw:pump,starts:[[-11,0,0]],exit:(x,y,dx)=>dx===1 && x===-13?[106,1,true]:null},
  CMP08:{draw:archive,starts:[[-11,0,0]],exit(x,y,dx){
    if(dx===1 && x===19 && Math.abs(y)<=1)return [106,5,false];
    if(dx===1 && x===-13)return [106,2,true];
  }},
  CMP09:{draw:sanctuary,starts:[[0,-3,90]],exit:(x,y,dx,dy)=>dy===1 && y===-5?[106,3,true]:null}
};
