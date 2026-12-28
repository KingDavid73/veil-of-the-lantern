// 64-unit cells. South gate at (0,-2), well court centered on (0,14).
export function village(area, put) {
  const paving="VPAVING", timber="VPLANK", stone="STNWALL", grass="VRMOSS";
  const ground=(x,y,u,v,flat=paving,h=0)=>area(x,y,u,v,h,flat,215,stone);
  const wall=(x,y,u,v,h=160,face=stone)=>area(x,y,u,v,h,"VROOFS",188,face);
  const beam=(x,y,u,v,h=128)=>wall(x,y,u,v,h,timber);
  const lantern=(x,y)=>put(x,y,30211);
  const casks=(x,y)=>put(x,y,30302);
  const tree=(x,y)=>put(x,y,30200);
  const fern=(x,y)=>put(x,y,30209);
  const lane=(x,y,u,v)=>ground(x,y,u,v,"VRPATH");

  ground(-21,0,21,34,grass);
  for(const x of [-21,21]) wall(x,0,x,34,148);
  wall(-21,34,21,34,180);
  wall(-21,0,-2,0,148);
  wall(2,0,21,0,148);
  ground(-1,-4,1,-3,"VRDIRT");
  ground(-1,-2,1,8);
  area(-1,-2,1,-1,0,paving,178,stone,152);
  put(0,-2,30208);
  for(const x of [-2,2]){
    wall(x,-2,x,0,212);
    lantern(x*.64,.6);
  }

  // Main court, cart tracks and orchard / mill lanes.
  ground(-7,8,6,20);
  ground(-2,1,2,8);
  lane(-20,13,-8,15);
  lane(7,13,20,15);
  lane(-1,21,2,33);
  lane(3,24,14,26);
  lane(3,4,17,6);
  lane(10,7,12,12);
  lane(-20,5,-11,6);
  lane(-20,7,-20,12);
  ground(-3,13,-1,15,"STNFLOOR",8);
  put(-2,14,30300);
  put(-3.2,15.2,30305);
  put(1.8,17,30307);
  put(0,20,30512);
  put(-12,12,30401); put(-14,16,30401); put(-12,14.9,30404);
  put(17,15.8,30502);
  put(11,23.4,30203); put(11,26.6,30203);
  put(.5,35.7,30208);
  // Link the mill, well and grove with a single walkable trough.
  area(0,15,19,15,4,timber,190,timber,512,87);
  area(3,16,3,25,4,timber,190,timber,512,87);
  ground(0,17,2,19,"STNFLOOR",6);
  lantern(2.5,17);
  put(5,18,30301);
  put(-6,11,30301);
  casks(-6,9); casks(6,19);
  lantern(4,17); lantern(-5,10);

  // Shells use a thick, walkable doorway and a separate covered interior.
  // Step the ridge above the eaves and break the silhouette with a chimney.
  function cottage(x,y,w,d,door,south=true){
    const r=x+w-1, n=y+d-1, front=south?y:n;
    wall(x,y,r,n,136,"VWINDOW");
    for(const end of [x,r]){
      beam(end,y,end,y,136);
      beam(end,n,end,n,136);
    }
    beam(x+1,south?n:y,r-1,south?n:y,136);
    wall(x+1,y+1,r-1,n-1,180,"VROOFS");
    wall(x+2,y+2,r-2,n-2,214,"VROOFS");
    wall(r-1,south?n-1:y+1,r-1,south?n-1:y+1,222);
    if(door===null) return;
    area(x+1,y+1,r-1,n-1,16,timber,179,timber,122);
    area(x+2,y+2,x+2,n-2,42,timber,196,timber,122);
    lantern(x+2,y+2);
    area(x+1,y+2,x+1,n-2,30,timber,176,timber,122);
    area(door,front,door+1,front,16,timber,194,timber,112);
    const back=south?n-1:y+1;
    put(x+1.6,back,30308);
    casks(r-1,back);
    area(r-2,back,r-2,back,43,timber,218,timber,122);
    lantern(r-2,back);
    const step=south?front-1:front+1;
    ground(x,step,r,step,timber,12);
    lantern(door-.8,step);
  }
  // Gate watch, bakery, family porch, smithy and the back lanes.
  cottage(-10,2,7,6,-6,false);
  put(-1.7,5,30304);
  put(-7,7.8,30302);
  put(-1,7,30030);
  cottage(5,2,5,5,null);
  cottage(-14,18,8,7,-10);
  put(-8,17,30303);
  put(-13,16.8,30306);
  cottage(8,17,7,6,10);
  put(9,9,30207);
  cottage(-19,7,5,5,null);
  cottage(14,7,6,5,16,false);
  cottage(-11,27,7,6,null);
  cottage(5,28,7,5,null);
  cottage(15,18,5,5,null);
  put(7,9,30206); put(13.5,4,30206);
  casks(8,8); casks(16,4); casks(18,12);
  put(17,29,30306);

  // Behind the west barrels a stair turns into a low, lamp-lit store.
  casks(-9,10); casks(-12,10);
  for(let n=0;n<7;n++){
    area(-14+n,8,-14+n,9,-96+16*n,"STNFLOOR",155+n*9,stone);
  }
  area(-14,7,-9,7,52,timber,186,stone);
  area(-14,10,-9,10,36,timber,186,stone);
  area(-15,8,-15,9,-96,"STNFLOOR",150,stone,4);
  area(-19,8,-16,10,-96,"STNFLOOR",146,stone,6);
  lantern(-14,9); lantern(-18,10);
  casks(-19,8); casks(-17,10);

  // Orchard arch, mill sluice and low root tunnel.
  for(const x of [-20,20]){
    wall(x,12,x,12,200); wall(x,16,x,16,200);
    lantern(x*.94,14);
  }
  area(-21,13,-20,15,0,paving,182,stone,124);
  area(20,13,20,15,112,timber,204,timber,512,73);
  area(21,13,21,15,0,paving,198,stone);
  area(22,13,23,15,0,"MFLOUR",175,stone,124);
  put(19.3,14,30405);
  put(0,14,30509);
  put(-18,9,30510);
  put(-18,17.5,30401);
  put(-16,11.8,30204);
  put(-9,12,30401);
  lane(-17,16,-15,21);
  area(13,24,15,26,0,"VRLEAF",138,stone,82);
  wall(13,23,19,23,140); wall(13,27,19,27,144);
  area(16,24,16,26,124,"VRLEAF",170,timber,224,91);
  area(17,24,17,26,0,"VRLEAF",160,stone,100);
  area(18,24,18,26,0,"VRMOSS",182,stone,100);
  wall(19,24,19,26,150);
  put(12,25,30609);
  put(14,25,30610);
  area(3,26,12,26,-4,"VRLEAF",162,stone,512,93);
  put(13,23,30202); put(15,27,30203);
  // Tall northern arch contrasts with the low grove entrance.
  wall(-3,29,-2,31,222); wall(3,29,4,31,222);
  area(-1,29,2,31,0,paving,166,stone,172);
  area(-1,32,2,32,184,"VRMOSS",190,timber,512,92);
  put(.5,32,30611);
  area(-1,33,2,34,0,"VPAVING",208,stone,148);
  area(-1,35,2,36,0,"VPLANK",180,timber,148);
  for(const x of [-2,3]) wall(x,32,x,36,200);
  put(1.75,33,30207);
  lantern(-1,28); lantern(2,28);
  for(const [x,y] of [[-17,4],[-12,3],[18,2],[4,7],[-18,21],[-16,27],
    [-4,22],[5,22],[18,30],[-18,31],[13,30],[-13,29]]){
    tree(x,y); fern(x+.7,y-.6); fern(x-.6,y+.5);
  }
}
