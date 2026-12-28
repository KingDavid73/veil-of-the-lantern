const slate="HSLATE", stone="STNFLOOR", wire="HBRASS", wood="HPLANK";
function build(a,p){
  const pad=(x,y,r,n,h=0,f=stone,tag=0,light=181,roof=512,face="HSTONE")=>
    a(x,y,r,n,h,f,light,face,roof,tag);
  const pier=(x,y,h=192)=>pad(x,y,x,y,h,slate,0,162);
  const gate=(y,id)=>pad(-2,y,2,y,156,wire,id,167,512,wire);
  const camp=(y)=>{
    pad(-2,-8,2,0,0,wood,0,156,154);
    for(const x of [-3,3])pier(x,0);
    p(-1,y,30030);p(1,y,30404);p(2,y,30404);
  };
  return {pad,pier,gate,camp};
}
function war(a,p){
  const {pad,pier,gate,camp}=build(a,p);
  pad(-6,-2,6,7);camp(-1);
  p(-2,3,31100);p(3,4,31002);
  p(1,2,31131);p(-2,-1,31130);
  for(const d of [-1,1]){
    const strip=(x,y,r,n,...rest)=>d<0?pad(-r,y,-x,n,...rest):pad(x,y,r,n,...rest);
    strip(6,1,17,5,0,d<0?wood:slate);
    strip(10,4,20,23,0,stone);
    strip(14,5,15,20,0,wire,d<0?201:202,236);
    strip(7,8,9,11,0,wood);
    strip(5,9,7,10,0,stone);
    strip(5,8,5,11,142,wire,d<0?203:204,169,512,wire);
    // Each disabled supply line lights a return cut to the central arch.
    strip(6,9,13,10,0,slate,d<0?214:215,139);
    p(d*6,10,30211);
    for(const y of [6,13,20])pier(10*d,y);
    p(d*8,3,d<0?30801:30804);
    p(d*11,5,30404);p(d*19,13,30404);
    p(d*12,9,31132);p(d*19,10,31104);
    p(d*11,16,31134);p(d*18,21,31133);
  }
  for(const [x,y] of [[-13,7],[-17,11],[-13,15]]){
    pad(x-1,y-1,x+1,y+1,24,wood,0,181,512,wood);p(x,y,30801);
  }
  p(-15,19,31101);p(-15,22,31102);p(-17,20,31103);
  p(-18,15,31104);p(-14,12,31105);
  p(-16,17,31104);p(-16,8,31128);p(-13,18,30404);
  for(const y of [7,12,16])pad(16,y,18,y,89,slate);
  pad(11,17,19,22,16,slate,0,195);
  p(14,19,31106);p(12,10,31107);p(18,18,30404);
  p(15,14,31128);p(19,17,31132);p(12,21,31104);
  pad(21,15,21,18,145,slate,205);
  pad(22,13,28,20,0,"VRASH",0,142,152);
  pad(23,16,24,17,5,wood);pad(26,16,27,17,5,wood);
  p(24,17,31108);
  pad(-4,7,4,13);pad(-2,14,2,25,0,slate);
  pad(-4,9,4,10,0,wood);
  pad(-1,11,1,13,0,wood);
  for(const x of [-2,2])p(x,13,30211);
  gate(14,206);p(0,12,31109);
  for(const x of [-3,3])for(const y of [14,18,22])pier(x,y,164);
  p(0,22,31102);
  p(-2,19,31125);p(2,19,31126);
}
function convergence(a,p){
  const {pad,pier,gate,camp}=build(a,p);
  pad(-10,-2,10,17);camp(-1);
  p(-2,-1,31131);
  for(const d of [-1,1]){
    const x=d*4;
    pad(x-2,1,x+2,14,0,wire,d<0?207:208,145);
    p(x,6,d<0?31110:31111);
    for(const y of [4,10,15])pier(d*8,y,112);
    p(d*9,12,30404);
  }
  p(-2,2,31112);p(0,13,31113);
  pad(-15,9,-11,12,0,wood,0,143,144);p(-14,11,31114);
  pad(-2,18,2,21,0,wood);gate(18,209);
  pad(-13,22,13,42,0,stone);
  pad(-5,22,-3,34,-8,"MWATER",210,223);
  pad(3,22,5,34,-8,wire,211,215);
  // The two inlets meet under the hand. The east one passes under the cover.
  pad(-2,28,-1,29,-8,"MWATER",210,223);
  pad(1,28,2,28,-8,wire,211,215);
  pad(0,28,0,30,4,wood,0,233);
  pad(-4,25,-4,27,-4,wood,216,189);
  pad(4,25,4,27,-4,wood,217,189);
  // A shelter lip faces the high walk, leaving the bypass flank exposed.
  pad(2,29,2,32,0,wood,213,202,512,wire);
  p(-4,26,31115);p(4,26,31116);p(0,29,31117);
  p(-2,23,31002);p(-8,26,30404);p(-7,27,30404);p(-9,28,30030);
  p(0,34,31118);p(8,27,30806);
  for(const x of [-7,6])pad(x,33,x+1,35,96,slate);
  for(let i=0;i<5;i++)pad(9,32+i,11,32+i,16*(i+1),stone);
  pad(8,37,12,40,80,slate);
  pad(-2,43,2,47,0,wood);gate(43,212);
  for(const x of [-7,7])p(x,41,31129);
  // The conduit is only a tile thick. Walk round to the timber repair.
  pad(-11,35,-9,35,121,wire,0,210,512,wire);
  pad(-11,36,-9,36,62,wood,0,192,512,wood);
  for(const x of [-11,-10,-9])pad(x,36,x,36,x===-10?71:66,slate,0,150,512,wood);
  p(-4,31,31122);
  p(3,32,30404);p(4,32,30404);p(5,32,30404);
  pad(-10,48,10,69,0,"VRMOSS",0,230);
  pad(-2,48,2,61,0,"VRDIRT",0,248);
  pad(-1,62,3,64,0,"VRDIRT",0,240);
  pad(2,65,6,69,0,"VRDIRT",0,222);
  for(const d of [-1,1]){
    for(const y of [49,52,63,67])p(d*(y===67?8:5),y,30200);
    for(const y of [50,54,62,65])p(d*4,y,30209);
    pad(d<0?-10:6,55,d<0?-6:10,60,119,"VROOFS",0,218,512,"VWINDOW");
    pad(d<0?-10:7,56,d<0?-7:10,59,153,"VROOFS",0,198,512,"VROOFS");
    p(d*5,56,30211);
  }
  pad(-4,54,-2,57,4,"VPAVING",0,235);
  p(-3,56,30300);p(-4,59,30306);p(3,58,31124);p(3,56,30302);
  p(1,57,31120);p(1,54,31121);
  p(-1,65,30200);p(2,69,30200);p(5,69,30200);p(0,67,30201);
  p(0,47,31123);
}
const back=(target,pos)=>(x,y,dx,dy)=>dy===1 && y===-6 && Math.abs(x)<=2?[target,pos,true]:null;
export const threshold={
  CMP21:{draw:war,starts:[[0,-4,90],[0,20,270,1]],exit(x,y,dx,dy){
    if(dy===1 && y===23 && Math.abs(x)<=2)return [122,0,false];
    return back(120,1)(x,y,dx,dy);
  }},
  CMP22:{draw:convergence,starts:[[0,-4,90]],exit:back(121,1)}
};
