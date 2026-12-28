// Coordinates in 64-unit squares. Each pass has a safe return on its lower side.
const rock="STNWALL", cut="STNFLOOR", iron="HBRASS", board="HPLANK", ash="VRASH";
function site(a,p){
  const slab=(x,y,u,v,h=0,f=cut,tag=0,l=198,roof=512,wall="HSTONE")=>a(x,y,u,v,h,f,l,wall,roof,tag);
  const pier=(x,y,h)=>slab(x,y,x,y,h,iron,0,164,512,iron);
  const rise=(x,y,count,h,dy=1)=>{for(let n=0;n<count;n++)slab(x,y+n*dy,x+2,y+n*dy,h+16*(n+1));};
  const flag=(x,y)=>p(x,y,30802);
  // High outcrops keep the mountain skyline visible past the playable edge.
  const ridge=(x,y,u,v,h)=>{
    slab(x,y,u,v,h,ash,0,198,512,rock);
    for(let i=x;i<=u;i+=3)slab(i,y,i,v,h+48+(Math.abs(i*7)%4)*32,ash,0,198,512,rock);
  };
  return {slab,pier,rise,flag,ridge};
}
function station(a,p){
  const {slab,pier,rise,flag,ridge}=site(a,p);
  slab(-15,-6,15,20,-64,ash);
  ridge(-15,17,15,20,160);
  slab(-3,-7,3,2,0,board,0,154,148);
  for(const x of [-3,3])for(const y of [-4,1])pier(x,y,158);
  slab(-8,2,8,8,0,cut);
  slab(-5,2,5,5,0,board);
  p(-2,4,30800);p(1,2,30030);p(2,4,30819);
  p(-1,2,31126);
  // Two material trails start at the engineer's porch.
  slab(-8,5,-2,6,0,"HCOBBLE",0,216);
  slab(-8,7,-6,8,0,"HCOBBLE",0,219);
  slab(2,5,8,6,0,board,0,206);
  slab(6,7,8,8,0,board,0,206);
  for(const x of [-5,5])flag(x,7);
  p(-8,8,30806);p(8,8,30801);
  // Left stair to the shrine. Right track drops to the iron yard.
  rise(-8,9,5,0);
  slab(-9,14,-5,16,80);p(-9,14,30806);
  for(let i=0;i<4;i++)slab(6,9+i,8,9+i,-16*(i+1),board);
  slab(5,13,9,16,-64,iron);p(9,14,30801);
  for(const x of [5,9])pier(x,12,132);
  for(const x of [-3,0,3]){
    slab(x-1,13,x+1,16,184-Math.abs(x)*16,rock);
    p(x,14,30804);
  }
  slab(-3,9,3,12,-64,iron,130,165);p(1,10,30801);
  rise(-1,12,4,-64,-1);
  rise(-8,-2,4,-64);
  rise(5,-2,4,-64);
  rise(-11,11,4,-64,-1);
  rise(10,12,4,-64,-1);
  slab(-18,4,-15,6,0,board,0,191,128);
  flag(-14,4);
  // West watch hut with a shutter that drops after the relay is quiet.
  slab(-14,3,-9,7,0,board,0,162,128);
  slab(-12,3,-12,7,128,iron,131,150,128,iron);
  p(-13,6,30815);p(-10,6,30726);
  slab(9,3,14,6,0,iron);p(11,5,30806);
  slab(12,3,12,6,164,iron,132,180,512,iron);
  for(const y of [2,7])slab(9,y,14,y,166);
  slab(14,3,14,6,0,iron);slab(15,3,15,6,180);
}
function yard(a,p){
  const {slab,pier,flag,ridge}=site(a,p);
  slab(-9,-5,10,21,0,ash);
  slab(-2,-7,2,-3,0,board,0,192);
  p(-3,-1,30404);
  for(const x of [-6,1])slab(x,-4,x+2,14,0,board);
  for(const [x,y] of [[-4,1],[2,5],[-4,9]]){
    slab(x-1,y,x+1,y+1,42,iron,0,160,512,iron);
    p(x,y,30801);
  }
  slab(6,1,9,8,-16,iron,133,142);p(8,5,30804);
  p(4,10,30807);p(7,5,30819);p(-7,6,30404);
  // Rail sleepers, an insulated switch pad and full-height cover.
  for(const y of [-2,3,8,12])slab(-2,y,0,y,4,board);
  slab(3,9,5,11,8,"HCOBBLE",0,226);
  slab(4,11,4,14,8,iron,135,158);
  slab(1,14,3,14,8,iron,135,158);
  slab(2,6,3,6,94,board,0,164,512,board);
  slab(-5,10,-4,10,94,board,0,164,512,board);
  for(const x of [-4,5])pier(x,13,211);
  // Freight cage fills the only breach in the high wall.
  slab(-9,15,10,21,240,rock);
  slab(-2,15,2,17,0,iron,134,215,512,iron);
  slab(-3,18,3,21,128,board);
  p(0,17,30808);flag(-2,18);flag(2,18);
  p(7,11,30500);
  p(-2,12,31128);
  p(-6,8,31104);p(8,10,31104);p(-2,5,30404);
  slab(-14,8,-10,12,0,board,0,143,116);
  for(const y of [8,12])slab(-14,y,-10,y,142,board,0,180,512,board);
  p(-13,11,30815);p(-12,9,30404);
  ridge(-9,22,10,23,264);
}
function stair(a,p){
  const {slab,pier,flag,ridge}=site(a,p);
  slab(-13,-5,13,21,0,ash);
  slab(-2,-7,2,0,0,cut);
  slab(1,1,3,5,72,rock);
  slab(-1,4,0,6,72,rock);
  slab(-9,-2,3,3,0,cut);
  for(const x of [-10,-4])slab(x,4,x,8,94,"HCOBBLE");
  for(const x of [-9,-5])p(x,4,30802);
  for(const x of [-7,-1,3])slab(x,10,x,12,80,"HCOBBLE",0,224);
  slab(-1,10,0,10,171,rock);
  // The same narrow band joins each flame to its first submerged tread.
  slab(-7,1,-5,1,0,"HCOBBLE",136,219);
  slab(-7,2,-7,3,0,"HCOBBLE",136,219);
  p(-5,1,30809);flag(-9,2);
  // Each flight is a bank of tagged risers, not a teleport.
  for(let i=0;i<5;i++)slab(-8,4+i,-6,4+i,0,cut,140+i,209);
  slab(-11,9,6,13,80,cut);
  for(const x of [-9,-3,2])pier(x,9,164);
  p(4,12,30810);p(-10,12,30404);
  p(-6,12,31128);p(1,11,31104);p(4,20,31128);
  for(let i=0;i<5;i++)slab(5,14+i,7,14+i,80,cut,145+i,209);
  slab(5,10,7,13,80,cut);
  slab(4,12,6,12,80,"HCOBBLE",137,219);
  slab(6,13,6,13,80,"HCOBBLE",137,219);
  slab(2,19,10,23,160,cut);
  p(3,20,30804);p(7,20,30404);
  slab(5,20,7,23,160,board,0,233);
  for(const x of [4,8]){pier(x,22,310);flag(x,21);}
  slab(9,4,12,9,108,rock);p(10,7,30500);
  ridge(-13,22,1,24,208);
  // Maintenance alcove behind the buttress.
  slab(-12,13,-8,18,80,board,0,157,192);
  slab(-10,14,-8,15,196);
  slab(-12,13,-12,18,206,rock);
  slab(-9,13,-8,13,202,rock);
  p(-9,17,30815);p(-11,17,30404);p(-12,16,30211);
}
function crown(a,p){
  const {slab,pier,rise,flag,ridge}=site(a,p);
  slab(-11,-6,11,20,0,cut);
  slab(-11,-6,11,1,0,board,0,177,150);
  slab(-3,-8,3,-6,0,board,0,158,150);
  p(-2,-1,30811);p(2,0,30812);p(-5,-2,30404);
  for(const x of [-8,-4,4,8])pier(x,1,175);
  slab(-11,2,11,2,168,iron,150,203,512,iron);
  for(const x of [-9,9]){
    flag(x,4);slab(x-1,7,x+1,9,16,iron);
    p(x,9,30804);
  }
  for(const [x,y] of [[-6,5],[3,5],[-4,10],[5,11]])slab(x,y,x+1,y+2,105,rock);
  p(-8,7,30813);p(8,7,30814);
  p(-8,12,30817);p(8,12,30818);
  p(-7,10,31128);p(6,8,31104);p(0,11,30404);
  slab(-2,4,2,12,0,"HCOBBLE",151,194);
  for(const dir of [-1,1]){
    const feed=dir<0?153:154;
    slab(Math.min(dir*8,dir),3,Math.max(dir*8,dir),3,0,iron,feed,244);
    slab(dir*8,4,dir*8,6,0,iron,feed,244);
    slab(dir,4,dir,12,0,iron,feed,244);
  }
  rise(-1,13,4,0);slab(-6,17,6,20,64,cut);
  p(0,18,30816);p(0,20,30804);flag(-5,18);flag(5,18);
  slab(-13,11,-12,15,0,board);
  slab(-14,11,-14,15,148,iron,152,150,512,iron);
  slab(-19,11,-15,15,0,iron);p(-16,14,30806);
  // A dark return channel passes behind the gun, visible from the summit.
  slab(-11,14,-3,14,0,board,155,144);
  for(let i=0;i<3;i++)slab(-3,15+i,-3,15+i,16*(i+1),cut,155,144);
  slab(-3,18,-1,18,64,cut,155,144);
  flag(-12,15);
  slab(12,3,16,6,0,board,0,152,124);
  p(15,4,30815);p(14,5,30404);
  ridge(-11,21,11,23,128);
}
const south=(x,y,dy)=>dy===1 && y===-6 && Math.abs(x)<=2;
export const storm={
  CMP10:{draw:station,starts:[[0,-3,90],[7,13,270,1],[-7,13,270,2],[10,4,180,3],[-15,5,0,4]],
    exit(x,y,dx,dy){
      if(dx===1 && x===-17 && y>=4 && y<=6)return [114,0,true];
      if(dx===1 && x===13 && y>=3 && y<=6)return [113,0,false];
      if(dy===1 && y===-6 && Math.abs(x)<=3)return [106,4,true];
      if(dy===1 && y===14 && x>=5 && x<=9)return [111,0,false];
      if(dy===1 && y===14 && x>=-9 && x<=-5)return [112,0,false];
    }},
  CMP11:{draw:yard,starts:[[0,-3,90]],exit(x,y,dx,dy){
    if(south(x,y,dy))return [110,1,true];
    if(dy===1 && y===19 && Math.abs(x)<=3)return [113,0,false];
  }},
  CMP12:{draw:stair,starts:[[0,-3,90]],exit(x,y,dx,dy){
    if(south(x,y,dy))return [110,2,true];
    if(dy===1 && y===21 && x>=2 && x<=10)return [113,0,false];
  }},
  CMP13:{draw:crown,starts:[[0,-4,90]],exit(x,y,dx,dy){
    if(dy===1 && y===-7 && Math.abs(x)<=3)return [110,0,true];
    if(dx===1 && x===-18 && y>=11 && y<=15)return [110,3,true];
  }}
};
