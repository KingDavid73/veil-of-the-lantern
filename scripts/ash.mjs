const brick="HSTONE", boards="VPLANK", ash="VRASH", copper="HBRASS";
function works(area,p){
  const lay=(x,y,u,v,h=0,f="HCOBBLE",tag=0,light=189,roof=512,wall=brick)=>area(x,y,u,v,h,f,light,wall,roof,tag);
  function house(x,y,w,h){
    lay(x,y,x+w-1,y+4,h,"VROOFS",0,200,512,"VWINDOW");
    lay(x+1,y+1,x+w-2,y+3,h+38,"VROOFS",0,170,512,"VROOFS");
    lay(x+1,y+2,x+1,y+2,h+110,brick);
  }
  function lane(){
    lay(-2,-7,2,-2,0,boards,0,162,132);
    for(const x of [-3,3])lay(x,-5,x,-2,154,boards);
    p(2,-1,30726);
  }
  return {lay,house,lane};
}
function refuge(a,p){
  const {lay,house}=works(a,p);
  lay(-18,-4,18,23,0,ash);
  lay(-4,-7,4,0,128,boards);
  for(let j=1;j<=8;j++)lay(-2,j,2,j,128-16*j,brick);
  for(const x of [-3,3]){lay(x,0,x,6,148,boards);p(x,0,30802);}
  lay(-5,8,5,18);
  lay(-20,10,20,14);
  lay(-18,11,18,11,0,copper,170,229);
  lay(-2,17,2,26,0,brick);
  for(const x of [-17,-10,5,12])for(const y of [3,15])house(x,y,6,128+(x%3)*12);
  for(const x of [-18,18])for(const y of [9,15])lay(x,y,x,y,190,brick);
  for(const x of [-15,14])p(x,14,30726);
  p(-4,9,30905);p(-8,13,30502);p(7,13,30902);
  p(2,10,30901);p(-1,9,30030);p(4,9,30404);
  p(0,7,31130);
  for(const [x,y] of [[-4,15],[-2,17],[4,16],[5,13]])p(x,y,30900);
  for(const x of [-3,3])lay(x,19,x,26,206,brick);
  lay(-2,20,2,20,155,copper,171,182,512,copper);
  p(0,19,30903);p(1,23,30905);
  // A family shelter behind the kiln.
  lay(-15,0,-8,2,12,boards,0,155,124);
  for(const x of [-15,-8])lay(x,0,x,2,133,brick);
  p(-14,1,30918);p(-11,1,30211);
}
function aqueduct(a,p){
  const {lay,lane}=works(a,p);
  lay(-10,-3,10,20,0,boards);
  lane();
  lay(-2,2,2,18,-64,ash,172,166);
  for(const x of [-4,4])for(const y of [4,9,14])lay(x,y,x,y+1,131,brick);
  for(let i=0;i<4;i++)lay(-2,2+i,2,2+i,-16*(i+1),brick);
  for(let i=0;i<4;i++)lay(-2,15+i,2,15+i,-48+16*i,brick);
  lay(-9,2,-6,15,0,copper,173,230);
  lay(-10,16,-4,20,12,brick,0,210);
  lay(-8,16,-7,17,12,copper,178,162);
  lay(-7,18,-7,18,12,copper,178,162);
  p(-3,0,30904);p(-7,5,30906);p(-8,13,30502);
  p(-7,18,30907);
  p(7,10,30908);p(6,3,30404);
  p(8,15,31127);
  p(-8,6,31132);p(-6,12,31132);p(-5,17,31133);
  p(5,7,31135);p(7,16,31135);p(-8,10,30404);
  lay(10,7,14,12,0,boards,0,137,105);
  for(const y of [7,12])lay(11,y,14,y,128,brick);
  p(13,10,30918);p(12,8,30404);
  // The impression is accessible both with a full urn and after firing.
  lay(15,8,15,11,105,brick,181,176,105,copper);
  lay(16,8,20,11,0,brick,0,136,105);
  lay(18,10,20,11,8,boards,0,204,105);
  p(19,11,30919);p(20,8,30404);p(17,10,30211);
  for(const x of [-10,10])p(x,16,30802);
}
function granary(a,p){
  const {lay,house,lane}=works(a,p);
  lay(-13,-3,13,23,0,ash);
  lane();
  lay(-4,-2,4,21,0,boards);
  for(const x of [-13,8])for(const y of [1,14])house(x,y,6,182);
  lay(-9,8,9,11,-64,brick);
  lay(-2,8,2,11,-64,boards,174,204);
  lay(3,8,5,11,-64,boards,175,184);
  for(let j=0;j<4;j++)lay(-9+j,8,-9+j,11,-16*(j+1),brick);
  for(let j=0;j<4;j++)lay(6+j,8,6+j,11,-64+16*j,brick);
  lay(-12,7,-10,13,0,boards,0,151,106);
  p(-11,10,30918);p(-12,12,30404);
  p(-3,6,30909);p(4,13,30910);p(0,3,30911);
  p(-2,3,30404);p(-1,3,30404);
  p(-4,2,30900);p(3,1,30030);p(4,2,30404);p(5,2,30404);
  for(const [x,y] of [[-6,4],[6,5],[1,15],[-4,18],[7,17]]){
    lay(x,y,x+1,y,40,boards);p(x,y,30902);
  }
  for(const x of [-5,6])p(x,13,30802);
  lay(-6,7,6,7,0,copper,176,184);
  lay(-3,4,-3,6,0,copper,179,215);
  lay(-2,4,0,4,0,copper,179,215);
  lay(4,12,4,13,0,copper,180,216);
  p(-3,7,30204);p(4,14,30204);
  p(0,19,30802);
  p(-4,5,31132);p(6,14,31132);p(-6,16,31135);
  p(3,19,31133);p(-3,14,30404);
}
function shrine(a,p){
  const {lay,lane}=works(a,p);
  lay(-12,-3,12,20,0,brick,0,146,248);
  lane();
  for(const x of [-10,-5,5,10])for(const y of [3,10,17])
    lay(x,y,x,y+1,248,brick,0,144,248,copper);
  lay(-2,0,2,16,0,copper,177,241,248);
  lay(-3,12,3,16,16,brick,0,226,248);
  lay(-3,16,3,16,155,copper,0,244,248,copper);
  p(0,13,30912);p(-6,7,30913);p(-3,14,30914);p(3,14,30915);
  p(8,7,30917);p(-8,2,30404);p(-7,2,30404);p(4,1,30030);p(3,2,30404);p(4,3,30404);
  p(0,18,30918);p(9,17,30905);
  for(const side of [-1,1]){
    p(7*side,6,31132);p(4*side,9,31135);p(8*side,14,31134);
    p(9*side,9,30404);
  }
  p(-7,13,31133);
}
const back=(pos)=>(x,y,dx,dy)=>dy===1 && y===-6 && Math.abs(x)<=2?[114,pos,true]:null;
export const plain={
  CMP14:{draw:refuge,starts:[[0,-3,90],[-15,12,0,1],[15,12,180,2],[0,22,270,3]],
    exit(x,y,dx,dy){
      if(dy===1 && y===-6 && Math.abs(x)<=4)return [110,4,true];
      if(dx===1 && x===-19 && y>=10 && y<=14)return [115,0,true];
      if(dx===1 && x===18 && y>=10 && y<=14)return [116,0,false];
      if(dy===1 && y===24 && Math.abs(x)<=2)return [117,0,false];
    }},
  CMP15:{draw:aqueduct,starts:[[0,-4,90]],exit:back(1)},
  CMP16:{draw:granary,starts:[[0,-4,90]],exit:back(2)},
  CMP17:{draw:shrine,starts:[[0,-4,90],[0,12,270,1]],exit:back(3)}
};
