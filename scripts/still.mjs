const stone="VPAVING", oak="VPLANK", brass="HBRASS";
function rooms(area,p){
  const floor=(x,y,r,n,h=0,f=stone,light=209,roof=512,tag=0,face="STNWALL")=>
    area(x,y,r,n,h,f,light,face,roof,tag);
  const wall=(x,y,r,n,h=174,f="VWINDOW")=>floor(x,y,r,n,h,"VROOFS",188,512,0,f);
  const lamp=(x,y)=>p(x,y,30211);
  const pillar=(x,y,h)=>floor(x,y,x,y,h,oak,172,h,0,brass);
  return {floor,wall,lamp,pillar};
}
function court(a,p){
  const {floor,wall,lamp}=rooms(a,p);
  // A short, enclosed throat gives the tether a clear silhouette.
  floor(-3,-7,3,3,0,brass,161,144);
  floor(-3,3,3,3,144,brass,218,144,181,brass);
  p(0,1,31000); p(2,2,30916);
  floor(-8,4,8,13,-16,"VRLEAF");
  floor(-2,4,2,13,0,"VRPATH");
  for(const x of [-6,5])wall(x,7,x+1,9,206,"HSTONE");
  floor(-4,7,4,9,-12,stone,155,104);
  for(const x of [-2,2])a(x,7,x,9,-12,stone,179,"HSTONE",104,189);
  p(-3,8,31001);lamp(3,9);p(5,11,30900);
  p(-7,5,30200);p(7,12,30200);
  // West kitchen, east records, north passage. Return starts face into court.
  floor(-11,14,12,27);
  floor(-3,16,3,22,4,"VRMOSS");
  floor(-1,14,1,25);
  wall(-11,14,-6,15);wall(-11,24,-6,27);
  floor(-12,16,-6,23,8,oak,236,132,182);
  wall(-13,16,-13,23,151,oak);
  for(const y of [16,19,23])wall(-6,y,-6,y,155,oak);
  p(-9,18,31002);p(-11,20,30308);p(-10,22,31003);
  p(-4,21,31004);p(-4,22,30204);lamp(-7,17);
  // A serving runner connects the server's post with the records entrance.
  floor(-4,20,-2,20,4,oak,221);
  floor(-1,20,5,20,0,oak,221);
  wall(6,14,12,17);wall(6,22,12,27);
  floor(6,18,14,21,0,oak,172,138);
  p(8,21,31006);p(6,18,30204);p(6,21,30204);
  for(const x of [-4,4]){p(x,16,30200);p(x,24,30726);}
  wall(-5,26,-3,31);wall(3,26,5,31);
  floor(-2,26,2,31,0,stone,201,144);
  floor(-2,27,2,27,144,oak,167,144,183,brass);
  p(0,26,31005);p(2,25,31013);
  for(const x of [-2,2])lamp(x,26);
}
function hall(a,p){
  const {floor,lamp,pillar}=rooms(a,p);
  floor(-2,-7,2,1,0,oak,165,116);
  floor(-9,0,9,23,0,oak,182,225);
  floor(-1,0,1,16,0,brass,212,225);
  for(const x of [-9,9])floor(x,0,x,23,225,oak,215,225,0,"HBOOKS");
  for(const y of [2,7,12,17,22]){
    for(const x of [-7,7]){pillar(x,y,225);lamp(x*.87,y);}
  }
  for(const [x,y] of [[-4,3],[4,6],[-4,9],[4,12]])p(x,y,31006);
  floor(-6,5,2,5,0,brass,206,225,184,brass);
  floor(-2,11,6,11,0,brass,206,225,185,brass);
  p(4,3,31007);p(-3,8,31008);
  floor(-4,8,-2,8,0,stone,226,225);
  p(-4,8,30204);
  floor(-5,16,5,21,12,stone,231,225,186);
  p(-3,18,31009);p(3,18,31010);p(0,21,31011);
  p(0,16,31006);p(-5,17,30204);p(5,17,30204);
  // A closed serving hatch behind the tray returns straight to the oven.
  floor(2,22,4,22,132,oak,168,132,191,oak);
  // The bookcases form a continuous wall on both sides of the opening.
  floor(2,23,4,27,0,oak,233,132);
  for(const x of [1,5])floor(x,22,x,27,225,oak,168,225,0,"HBOOKS");
  p(3,27,30308);lamp(2,24);lamp(4,24);
}
function passage(a,p){
  const {floor,wall,lamp}=rooms(a,p);
  floor(-2,-7,2,0,0,stone,180,130);
  floor(-9,0,9,11,0,stone,227);
  floor(-8,2,-3,9,12,oak,185,150);
  for(const x of [-8,-3])for(const y of [2,9])wall(x,y,x,y,158,oak);
  wall(-8,3,-8,7,154,"HBOOKS");
  p(-6,5,31003);p(-4,7,31012);p(-7,8,31013);
  floor(-9,8,-9,10,152,oak,188,152,187,brass);
  for(let i=0;i<6;i++)floor(-10-i,8,-10-i,10,16*(i+1),stone);
  floor(-19,6,-16,12,96,oak,158,230);p(-17,9,31014);lamp(-19,10);
  p(3,4,31002);p(0,8,31015);
  floor(0,6,0,11,0,"HSLATE",179,512,192);
  for(const x of [-2,2])p(x,9,30204);
  for(const x of [-3,3])wall(x,11,x,16,196,"HSTONE");
  floor(-2,12,2,16,0,stone,184,132);
  floor(-2,13,2,13,132,oak,166,132,188,brass);
  floor(-8,17,8,27);
  for(const x of [-4,4])for(const y of [18,22,26])wall(x,y,x,y,152,brass);
  p(0,22,31016);p(-6,21,31017);p(6,18,30404);
  floor(-6,19,-1,19,0,brass,207);
  floor(-6,20,-6,21,0,brass,207);
  lamp(-7,21);
  floor(-2,28,2,32,0,oak,209,158);
  floor(-2,28,2,28,158,brass,202,158,190,brass);
  p(0,26,31018);p(-2,26,30804);p(2,26,30804);
}
function back(pos){
  return (x,y,dx,dy)=>dy===1 && y===-6 && Math.abs(x)<=2?[118,pos,true]:null;
}
export const still={
  CMP18:{draw:court,starts:[[0,-3,90],[10,19,180,1],[0,28,270,2],[-7,18,180,3]],
    exit(x,y,dx,dy){
      if(dy===1 && y===-6 && Math.abs(x)<=3)return [117,1,true];
      if(dx===1 && x===12 && y>=18 && y<=21)return [119,0,false];
      if(dy===1 && y===29 && Math.abs(x)<=2)return [120,0,false];
    }},
  CMP19:{draw:hall,starts:[[0,-3,90]],exit(x,y,dx,dy){
    if(dy===1 && y===25 && x>=2 && x<=4)return [118,3,false];
    return back(1)(x,y,dx,dy);
  }},
  CMP20:{draw:passage,starts:[[0,-3,90],[0,29,270,1]],exit(x,y,dx,dy){
    if(dy===1 && y===30 && Math.abs(x)<=2)return [121,0,false];
    return back(2)(x,y,dx,dy);
  }}
};
