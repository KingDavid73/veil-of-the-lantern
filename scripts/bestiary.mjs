import fs from "node:fs";
import { crc32 } from "node:zlib";
import { PNG } from "pngjs";

const root = new URL("../art/bestiary/", import.meta.url);
const out = new URL("../build/painted/sprites/", import.meta.url);
fs.mkdirSync(out, {recursive: true});

// Segment by silhouette rather than cutting across a blade at a grid boundary.
function poses({width:w, height:h, data}) {
    const cells = Array.from({length:30}, () => []);
    const seen = new Uint8Array(w*h);
    for (let i=0; i<w*h; i++) {
        if (seen[i] || data[i*4+3]<70) continue;
        const points=[i];
        seen[i]=1;
        let sx=0, sy=0;
        for (const p of points) {
            const x=p%w, y=Math.floor(p/w);
            sx+=x; sy+=y;
            for (const q of [p-w,p+w,x?p-1:p,x<w-1?p+1:p]) {
                if (!seen[q] && data[q*4+3]>=70) {
                    seen[q]=1;
                    points.push(q);
                }
            }
        }
        if (points.length<40) continue;
        const cell = Math.floor(sy/points.length*6/h)*5 + Math.floor(sx/points.length*5/w);
        for (const p of points) cells[cell].push(p);
    }
    return cells;
}

function frame(sheet, points) {
    const {width:w,height:h,data}=sheet;
    let left=w, top=h, right=0, bottom=0;
    for (const p of points) {
        const x=p%w, y=Math.floor(p/w);
        left=Math.min(x,left); right=Math.max(x,right);
        top=Math.min(y,top); bottom=Math.max(y,bottom);
    }
    const sprite = new PNG({width:right-left+1,height:bottom-top+1});
    sprite.data.fill(0);
    for (const p of points) {
        const dest = (Math.floor(p/w)-top)*sprite.width + p%w-left;
        data.copy(sprite.data, dest*4, p*4, p*4+4);
    }
    // GZDoom's grAb origin is relative to the cropped image, at the feet.
    const chunk=Buffer.alloc(20);
    chunk.writeUInt32BE(8);
    chunk.write("grAb",4);
    chunk.writeInt32BE(Math.round(sprite.width/2),8);
    chunk.writeInt32BE(sprite.height,12);
    chunk.writeUInt32BE(crc32(chunk.subarray(4,16)),16);
    const png=PNG.sync.write(sprite,{filterType:0});
    return Buffer.concat([png.subarray(0,33),chunk,png.subarray(33)]);
}

for (const file of fs.readdirSync(root).filter(f=>/^[A-Z]{4}\.png$/.test(f))) {
    const sheet=PNG.sync.read(fs.readFileSync(new URL(file,root)));
    const cells=poses(sheet);
    for (const [i,points] of cells.entries()) {
        if(points.length<500) throw Error(file+" missing pose "+i);
        const row=Math.floor(i/5);
        const letter=(row===5?"FGHIJ":"ABCDE")[i%5];
        const name=file.slice(0,4)+letter+["1","8"+letter+"2","7"+letter+"3","6"+letter+"4","5","0"][row];
        fs.writeFileSync(new URL(name+".png",out),frame(sheet,points));
    }
}
