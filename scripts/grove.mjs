// The south lip stays level so the cup is reachable without entering the pool.
export function grove(area, put) {
  const bank="MMASON", moss="VRMOSS", path="VRPATH";
  function patch(x,y,u,v,h,flat=moss,light=185,wall=bank){
    area(x,y,u,v,h,flat,light,wall);
  }
  for(let y=-19;y<=19;y++) for(let x=-19;x<=19;x++){
    const d=Math.hypot(x,y), wave=Math.sin(.6*x)+Math.cos(.8*y);
    const rim=d>14+wave;
    const shade=Math.round((189-2*y+wave*10)/8)*8;
    if(rim){
      patch(x,y,x,y,88+Math.round(2*wave)*8,"VRLEAF",150,"VRBANK");
      if(d<17 && (x*17+y*7)%4===0 && !(x<-7&&y<-7) && !(x>7&&y>7))
        put(x,y,(x+y)%3===0?30203:30200);
    } else if(d<6.8) patch(x,y,x,y,-8,"MWATER",205);
    else if(d<7.7) patch(x,y,x,y,0,"VPAVING");
    else patch(x,y,x,y,d>12.5?12:0,d>=8.5 && d<11.5?path:moss,shade);
  }

  // Southwest root passage. A narrow rill runs from the exit to the cup.
  patch(-17,-12,-8,-10,0,"VRLEAF");
  area(-18,-12,-17,-10,0,"VRDIRT",130,bank,112);
  area(-16,-12,-14,-10,0,"VRLEAF",150,bank,112);
  for(let x=-13;x<=-2;x++) patch(x,-11,x,-11,-4,"MWATER",224);
  patch(-2,-10,-2,-7,-4,"MWATER",224);
  patch(0,-9,0,-9,-4,"MWATER",224);
  patch(-1,-10,-1,-9,-4,"MWATER",224);
  put(-13,-11,30609); put(-12,-12,30608);
  put(-8,-9,30404); put(-10,-12,30030);
  // Pruning bench, shaded draw step, and offering ledge.
  patch(-13,-2,-11,2,12,"VPLANK",232,"MGATE");
  patch(-14,0,-14,0,16,bank);
  patch(-13,-1,-13,1,38,"MGATE",225);
  put(-12,0,30600); put(-13,-1,30211);
  for(let j=9;j<=12;j++) patch(-2,j,2,j,(j-8)*12,bank,152);
  patch(-2,13,2,14,48,"VPAVING",146);
  put(0,13,30601);
  patch(10,-2,13,2,14,"VRLEAF",195);
  put(12,0,30602); put(13,1,30203);
  patch(-1,-8,1,-8,16,bank,221);
  put(0,-8,30603);
  // Three dry cuts empty into the pool. Each has its own mouth at the cup.
  for(const d of [-1,1]){
    const tag=d<0?94:96;
    area(Math.min(d*11,d*7),0,Math.max(d*11,d*7),0,0,"MMASON",164,bank,512,tag);
    area(d*2,-8,d*2,-7,0,"MMASON",164,bank,512,tag);
  }
  for(let j=7;j<=12;j++)
    area(0,j,0,j,j>8?(j-8)*12:0,"VRPATH",164,bank,512,95);
  area(0,-7,0,-7,0,"MMASON",164,bank,512,95);
  put(0,3,30604);
  put(0,7,30605);
  for(const [x,y] of [[-12,5],[-11,-6],[6,-12],[8,10],[5,12],[-6,12],[11,-7],[-4,-13]]){
    put(x,y,x<0?30200:30202);
    put(x+.6,y-.7,30209);
  }
  // A fourth wet print is hidden beyond a bend above the carving.
  patch(9,7,13,9,12,"VRLEAF",152);
  patch(12,8,14,15,24,"VRASH",134);
  patch(13,13,17,16,32,"VRASH",130);
  put(10,8,30607); put(16,15,30606);
  for(const [x,y] of [[12,10],[14,14],[17,14],[-12,1],[-12,-1],[-1,13],[1,13],[12,-1],[12,1],[-1,-8],[1,-8],[-4,-10]])
    put(x,y,30608);
}
