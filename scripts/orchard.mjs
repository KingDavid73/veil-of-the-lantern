// East entrance at (19,0). The southern picking walk crosses above the rows.
export function orchard(area,put) {
  const leaf="VRLEAF", wood="VPLANK", stone="STNWALL";
  function bed(x,y,u,v,h=0,flat=leaf,light=204,wall=stone) {
    area(x,y,u,v,h,flat,light,wall);
  }
  bed(-25,-17,23,22,152,"VRMOSS",165,"VRBANK");
  bed(-17,-9,15,7);
  bed(-14,-10,12,-9);
  // Leave a clear line of sight to the shed porch between the broken walls.
  bed(-15,-1,18,1,0,"VRPATH");
  bed(-16,-1,-13,2,0,"VRPATH",215);
  bed(-17,2,-12,2,8,wood,222,wood);
  bed(11,-3,13,-2,0,"VRPATH");
  bed(15,-1,20,1,0,"VRDIRT");
  bed(21,-1,22,1,0,"VPAVING");
  for(const y of [-2,2]) bed(19,y,21,y,162,"VROOFS",198,wood);
  put(20,1,30211);
  put(13.6,-3,30204);

  // Broken orchard walls and cover for sidestepping the rush.
  for(const [x,y] of [[-8,3],[-4,-3],[2,3],[6,-3],[10,3]]){
    bed(x,y,x+2,y,46,"STNFLOOR");
  }
  for(let row of [-6,5]){
    for(let k=0;k<7;k++){
      const x=-10+k*3;
      put(x,row+Math.sin(k*2)*.7, row>0 && k<3?30202:30401);
    }
  }
  put(-5,0,30400);
  put(1,1.7,30302);
  put(-7,-3,30212);

  // Walkway with stairs at both ends and a concealed supply platform.
  for(let n=1;n<=4;n++){
    bed(11,-3-n,13,-3-n,n*16,wood,211,wood);
    bed(-16,-n-1,-14,-n-1,n*16,wood,210,wood);
  }
  bed(11,-10,13,-8,64,wood,210,wood);
  bed(-16,-10,10,-8,64,wood,210,wood);
  bed(-16,-7,-14,-6,64,wood,210,wood);
  bed(-4,-14,-2,-11,64,wood,188,wood);
  bed(-8,-15,-5,-13,64,leaf);
  put(-7,-14,30404); put(-2,-11,30302);
  put(-3,-12,30211); put(13,-9,30211);
  put(-15,-8,30211);

  // Roofed picking shed. North door joins the return track, west door
  // opens behind the cloth into the keeper's burial ground.
  bed(-19,3,-9,12,128,"VROOFS",190,wood);
  bed(-13,3,-12,3,128,"VROOFS",212,"VWINDOW");
  const shed=(x,y,u,v)=>area(x,y,u,v,12,wood,178,wood,124);
  shed(-18,4,-10,11);
  shed(-16,3,-14,3);
  shed(-11,12,-10,12);
  shed(-19,7,-19,8);
  put(-14,8,30402); put(-13,2,30211); put(-11,5,30302);
  area(-16,7,-14,8,24,wood,242,wood,124);
  put(-16,8,30211);
  put(-10,11,30211);
  put(-17,10,30302); put(-18,7,30204);
  bed(-22,7,-20,17,0,"VRASH",165);
  bed(-22,16,-15,19,0,"VRASH",170);
  put(-17,18,30403); put(-20,16,30211); put(-21,18,30202);
  put(-17,17,30209);
  // A buried spring opens behind the stone, below the orchard canopy.
  area(-18,20,-16,20,112,"MMASON",151,"MMASON",112,74);
  area(-20,21,-15,22,0,"MWATER",194,"MMASON",112);
  area(-20,22,-19,22,8,wood,228,"MMASON",112);
  put(-19,22,30407);put(-15,22,30404);

  // Break the long straight return corridor into two bends around trees.
  bed(-12,13,-3,15,0,"VRPATH");
  bed(-5,13,-3,17,0,"VRPATH");
  bed(-4,15,9,17,0,"VRPATH");
  // A gap in the graveyard hedge joins the picking walk behind the shed.
  bed(-15,16,-12,17,0,leaf,171);
  bed(-12,15,-11,17,0,"VRPATH",187);
  put(-13,16,30209);put(-11,16,30211);
  bed(7,13,9,16,0,"VRPATH");
  bed(8,13,17,15,0,"VRPATH");
  bed(15,2,17,12,0,"VRPATH");
  bed(14,3,14,8,150,"VRMOSS");
  area(15,6,17,6,112,wood,200,wood,512,72);
  put(16,6,30406);
  put(-5,17,30211);
  put(16,7,30211); put(17,2,30204);
  for(let x=-7;x<=13;x+=4){
    put(x,10,30201);
    put(x,19,30202);
  }
  for(let x=-19;x<=18;x+=4) put(x,-16,30200);
  for(let y=-10;y<20;y+=4){
    put(21,y+1,30201);
    put(-24,y,30202);
  }
}
