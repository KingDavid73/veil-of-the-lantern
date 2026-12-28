// West door at (-14,0). Two stairs flank the open wheel pit.
export function mill(area, put) {
  const stone="MMASON", wood="MGATE", floor="MFLOUR";
  function deck(x,y,u,v,h=0,tex=floor,light=184,tag=0,roof=280,side=stone){
    area(x,y,u,v,h,tex,light,side,roof,tag);
  }
  const lamp=(x,y)=>put(x,y,30211);
  const bin=(x,y,w,h)=>{
    deck(x,y,x+w-1,y+1,h,"VPLANK",176,0,280,wood);
    put(x+.55,y+.5,30501);
  };
  deck(-10,-5,13,10);
  deck(-16,-1,-11,1,0,"VPAVING",178,0,124);
  deck(-16,-1,-15,1,0,"VRDIRT",212,0,124);
  lamp(-11,.9);
  put(-11,0,30030);
  // Water rises to just below grade. A two-cell timber crossing rises flush.
  deck(-6,-2,1,1,-48,"VRPATH",160,81);
  deck(-1,2,1,8,-48,"VRPATH",155,81);
  deck(-6,-1,-3,0,-48,"VPLANK",180,82,280,wood);
  deck(-8,-2,-8,1,-16,stone);
  deck(-7,-2,-7,1,-32,stone);
  deck(-2,6,-2,8,-32,stone);
  deck(-3,6,-3,8,-16,stone);
  deck(2,-2,2,1,-32,stone);
  deck(3,-2,3,1,-16,stone);
  // The bridge needs level landings, independent of the channel stairs.
  deck(-8,-1,-7,0,0,"VPLANK",210);
  deck(2,-1,3,0,0,"VPLANK",210);
  // Extend the shortcut over the last three cells to the bin floor.
  deck(-2,-1,1,0,-48,"VPLANK",180,82,280,wood);
  deck(-1,3,1,4,-48,"VRPATH",174,81);
  put(0,6,30502);
  bin(-4,2,2,84);
  lamp(-4,5);
  bin(5,-4,2,68); bin(3,2,2,74); bin(10,1,2,60);
  bin(9,7,2,78); bin(-10,2,2,74);
  deck(7,5,9,6,32,stone,221);
  deck(7,4,8,4,16,stone);
  put(8,5,30500); put(12,9,30404);
  put(12,8,30501); put(11,-4,30302);
  // Upper gallery, divider, twin cups, and the test cup on the west side.
  deck(-10,11,13,18,96,"VPLANK",203);
  for(const x of [-7,4]){
    for(let n=0;n<6;n++) deck(x,5+n,x+2,5+n,16*(n+1),"VPLANK",192+6*n);
    lamp(x,5); lamp(x,10);
  }
  for(const [x,id] of [[-2,83],[4,84]]){
    deck(x-1,15,x+1,17,124,stone,190);
    deck(x,15,x,16,122,id===83?"MWATER":"VRPATH",212,id);
    deck(x,12,x,14,99,id===83?"MWATER":"VRPATH",212,id);
  }
  deck(0,15,2,15,116,wood,238);
  deck(0,12,2,14,96,"MFLOUR",222);
  // Draining the west trough exposes a ring below the gallery lip.
  deck(-4,11,-2,13,96,"MWATER",221,88,280,wood);
  deck(-4,10,-2,10,80,wood,200);
  put(.45,15,30503); put(-3,12,30504);
  lamp(-4,13);
  deck(7,15,7,15,112,stone,225);
  put(7,15,30505);
  lamp(-4,16); lamp(8,15);
  // Keep the west feeder beside the moving trough, not across its lip.
  deck(-1,11,-1,14,99,"MWATER",212,83);
  deck(4,11,4,11,99,"VRPATH",212,84);
  deck(-4,14,-3,14,96,wood,214);
  deck(-9,15,-8,16,120,stone,180);
  put(-8,15,30506);
  deck(-9,17,-7,17,96,"VPLANK",184,85,204);
  deck(9,14,12,17,112,"MFLOUR",226);
  put(11,16,30501); put(10,15,30302);
  // West service hatch lowers into the floor, exposing a recessed shop.
  deck(-11,6,-11,8,140,wood,162,86,140,wood);
  deck(-17,4,-12,10,0,"VPLANK",150,0,140);
  put(-10.22,7,30507); put(-10,8,30204);
  put(-15,7,30508); put(-14,9,30511); put(-16,9,30302); lamp(-14,8);
  deck(-17,5,-16,6,28,wood,184,0,140,wood); lamp(-16,6);
  // Uprights frame the loft and mark the wheel shaft.
  for(const x of [-8,11]) for(const y of [3,11]){
    deck(x,y,x,y,280,wood,165,0,280,wood);
  }
}
