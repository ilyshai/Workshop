// Original pixel rigs, in local pixels relative to ground centre. npm install pngjs
const {PNG}=require('pngjs'), fs=require('fs')
const W=128,H=96, sheet=new PNG({width:W*4,height:H*29})
const palette='171525 282536 39394a 4e515c 68717b 899295 b7b9ae ffe1af 492b30 764033 97573a b77549 d49659 213443 315666 548089 84b1ad 682333 c83929 ff772e ffd861 fff2b0 55dbdf'.split(' ').map(h=>Buffer.from(h+'ff','hex'))
let a,k,f
function dot(x,y,c){x=Math.round(x)+64;y=94-Math.round(y);if(x<0||x>=W||y<0||y>=H)throw Error([k,f,x,y]);a[y*W+x]=c}
function line(x,y,u,v,c,r=0){let n=Math.max(Math.abs(u-x),Math.abs(v-y),1);for(let i=0;i<=n;i++)for(let j=-r;j<=r;j++)for(let l=-r;l<=r;l++)if(l*l+j*j<=r*r+.5)dot(x+(u-x)*i/n,y+(v-y)*i/n+j,c)}
function plate(x,y,w,h,c=3,s=0){
 for(let j=-h;j<=h;j++)for(let i=-w;i<=w;i++){
 let d=Math.min(w-Math.abs(i),h-Math.abs(j),w+h-Math.abs(i)-Math.abs(j)-Math.ceil(Math.min(w,h)*.48))
 if(d>=0)dot(x+i+Math.round(j*s),y+j,d===0?0:j===h-1?c+2:j< -h*.35||i>w*.6?c-1:j>h*.28&&i<w*.35?c+1:c)
 }}
function ring(x,y,r,c=3){for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++){
 let d=Math.hypot(i,j);if(d<=r+.25)dot(x+i,y+j,d>r-1?0:d>r-2.2?j>i?c+2:c:d>r*.57?c-1:d>r*.36?0:c+1)}}
function rod(x,y,u,v,r=2,c=3){line(x,y,u,v,0,r+1);line(x,y,u,v,c,r);line(x,y+r,u,v+r,c+1)}
function spike(x,y,u,v,r,c=4){for(let i=0;i<=r;i++)line(x,y,u+(x-u)*i/(r+1),v+(y-v)*i/(r+1),i?c:0,r-i);line(x,y+r-1,u,v,c+1)}
function vent(x,y,n){for(let i=0;i<n;i++){line(x+i*3,y,x+i*3+1,y+3,1);dot(x+i*3,y-1,5)}}
function eye(x,y,w){line(x-w,y,x+w,y,0,1);line(x-w,y,x+w,y,f===2?20:19);dot(x+w,y,21)}
function leg(x,y,u,b,r,c){rod(x,y,b,Math.round(y*.49),r,c);rod(b,Math.round(y*.49),u,Math.max(3,r),r-1,3);plate(u+1,Math.max(2,r-2),r+2,Math.max(2,r-2),c);ring(b,Math.round(y*.49),r+1,c)}
// Tapered seams, edge light and chipped paint. Anchor wear to the
// start of each span so that adjacent animation poses share the pattern.
function finish(){
 const raw=a.slice()
 for(let j=1;j<H-1;j++){
 let span=0
 for(let x=1;x<W-1;x++){
 let i=j*W+x,c=raw[i]
 if(c!==raw[i-1])span=0
 span++
 if(![2,3,4,5,9,10,11,14,15].includes(c))continue
 let up=raw[i-W],down=raw[i+W],left=raw[i-1]
 if(left===0&&raw[i+1]===c)a[i]=c+1
 else if(down===0||down===1)a[i]=Math.max(1,c-1)
 else if(up===0&&span%9!==0)a[i]=c+1
 else if(span>2&&raw[i+2]===c){
 let depth=0
 while(depth<12&&raw[i-depth*W]===c)depth++
 let v=(span+Math.floor(depth/2)+k)%13
 if(depth>4&&v===0)a[i]=c-1
 else if(depth>4&&v===1)a[i]=c+1
 else if(depth===2&&(span%11===4||span%11===5))a[i]=c+1
 else if(depth===3&&span%11===4)a[i]=c-1
 else if(depth>6&&(span+depth)%2===0)a[i]=c-1
 }
 }}
}
function draw(){
 let t=f===1?1:0,q=f===2?-1:f===3?1:0,m=t?3:-3,Y=22+t+q*2,C=[10,4,14,3,10][k%5]
 if([6,21,24,26,28].includes(k)){
 let boss=k>=24,bear=k===26,deer=k===28,R=boss?2:1,X=R*10,B=deer?39:bear?31:14*R,A=B+R*4+t+q*2
 for(let side of [-1,1])leg(side*X,B,side*X-m*R-3,side*X-3,2*R,2)
 if(!bear&&!deer){rod(-X,B,-X-7*R,B+4*R,2*R);spike(-X-7*R,B+4*R,-X-14*R,B+(10+q*4)*R,3*R,3)}
 plate(0,A,X+4*R,(bear?10:6)*R,3,-.25)
 for(let i=0;i<3;i++)plate((i-1)*6*R,A+3*R,4*R,4*R,bear?4:deer?14:10,-.45)
 let hx=X+7*R+q*2,hy=A+(deer?20:bear?4:k===24&&f===3?14:1)
 rod(X,A,hx-3,hy,4*R,3)
 if(deer)for(let z of [-1,1]){
 let x=hx-4+z*4
 rod(x,hy+4,x+z*11,hy+16,1,11)
 for(let i=1;i<=3;i++)spike(x+z*i*3,hy+4+i*3,x+z*i*5-3,hy+13+i*3,2,11)}
 else if(bear)ring(hx-6,hy+8,5,10)
 else spike(hx-2,hy+3*R,hx-7*R,hy+10*R,3*R,3)
 plate(hx,hy,6*R,4*R,deer?14:4,-.3)
 plate(hx+5*R,hy-3*R,4*R,2*R,3)
 eye(hx+3*R,hy,2*R)
 for(let side of [-1,1]){
 let x=side*X
 leg(x,B,x+m*R,x+side*3*R, bear?7:deer?3:2*R,4)
 ring(x,B,4*R,deer?14:10);dot(x,B,20)}
 if(boss){
 for(let i=-1;i<=1;i++){let x=i*12;line(x-4,A+10,x+3,A+10,6);line(x-1,A+3,x+4,A+3,2);dot(x+1,A+6,7)}
 for(let x of [-X,X]){ring(x,B,6,3);ring(x,B,3,10);dot(x-1,B+1,7)}
 for(let j=0;j<3;j++)line(hx-9+j*3,hy+2,hx-6+j*3,hy+6,2)
 line(hx+4,hy-6,hx+15,hy-6,0)
 if(!deer)for(let i=0;i<3;i++)line(hx+6+i*3,hy-6,hx+6+i*3,hy-8,6)
 if(bear){plate(13,A+7,10,12,10,-.3);vent(8,A+5,4);ring(13,A,5,4);rod(-18,A+12,-19,A+24,3,4);plate(-19,A+24,5,2,3)}
 if(deer){for(let z of [-1,1])rod(hx-4,hy+2,hx-4+z*4,hy+6,2,10)}
 }
 vent(-4,A-3,3)
 if(k===24)for(let i=0;i<4;i++)spike(-22+i*7,A+9,-29+i*7,A+19+(i%2)*5,4,10)
 if(k===21)plate(-7,A+7,6,3,14)
 return}
 if([5,7,8,10,13,25].includes(k)){
 let R=k===25?2:1,b=10*R+t+q
 if(k===5||k===25){
 let pts=[[-10,12],[-19,20],[-17,30],[-8,36],[4,35],[10+q*5,29]]
 for(let i=1;i<pts.length;i++){let [x,y]=pts[i-1],[u,v]=pts[i];rod(x*R,y*R,u*R,v*R,2*R,3);ring(u*R,v*R,3*R,10)}
 spike((10+q*5)*R,29*R,(12+q*7)*R,21*R,3*R,11)}
 for(let i=-2;i<=2;i++){let x=i*7*R;rod(i*3*R,b,x,b+3*R,1*R);rod(x,b+3*R,x+Math.sign(i)*4*R+(i%2?m:-m),2,R,4)}
 plate(0,b+4*R,12*R,6*R,k===10?14:10,-.28);vent(-7*R,b+3*R,4)
 plate(9*R,b,6*R,4*R,3);eye(12*R,b,2*R)
 if(k===25){for(let i=0;i<3;i++){plate(-17+i*10,b+12,6,6,4,-.3);dot(-16+i*10,b+12,7)}
 ring(14,b,6,10);eye(23,b,4);for(let z of [-1,1])line(38,b+z*6,48,b+z*5,12)}
 if(k===8){for(let z of [-1,1]){rod(-5,20,z*9,28,2,10);plate(z*9,31,3,4,4)}}
 if(k===13)ring(-9,b,8,14)
 if(k===10)spike(-6,b+8,-10,b+17,3,14)
 if([5,7,25].includes(k))for(let z of [-1,1]){rod(9*R,b-2,19*R,b+z*3*R,2*R);spike(19*R,b+z*3*R,26*R,b+z*(q+2)*R,3*R,10)}
 return}
 if(k===27||k===18||k===11){
 let dragon=k===27,R=dragon?2:1
 if(dragon)for(let z=0;z<2;z++){
 let x=-31+z*17,y=65+q*9-z*5
 for(let i=0;i<5;i++){spike(x+9,y-7,x-18+i*6,y-25+i*2,5,14)}
 rod(0,21,x,y,3,3);rod(x,y,x-17,y-18,2,14)}
 if(dragon){plate(-8,26,13,9,14,.4);vent(-14,25,4);rod(-12,23,-22,13,3,4);rod(4,26,17,18,3,3);spike(17,18,25,10,4,10)}
 let path=k===11?[[-20,4],[-11,7],[0,6],[9,9],[15,15]]:[[-24,4],[-14,6],[-4,5],[4,9],[3,16],[0,22],[6,27],[13+q,26]]
 for(let i=1;i<path.length;i++){
 let [x,y]=path[i-1],[u,v]=path[i];rod(x*R,y*R+t,u*R,v*R+t,3*R,3)}
 for(let [x,y] of path)ring(x*R,y*R+t,4*R,dragon?14:10)
 let [x,y]=path.at(-1);x*=R;y=y*R+t
 spike(x-3,y+3,x-10*R,y+9*R,3*R,10);plate(x,y,7*R,4*R,4);plate(x+6*R,y-3*R,4*R,2*R,14);eye(x+4*R,y,2*R)
 return}
 if([16,20].includes(k)){
 let b=13+t*2
 for(let z of [-1,1]){rod(0,b,z*15,b+5,2);plate(z*15,b+4,4,5,10);line(z*15-8,b+10,z*15+8,b+10,5);line(z*15,b-2,z*15,b-5-q,22,1)}
 plate(0,b,10,6,k===16?10:14);eye(4,b,4)
 if(k===16){rod(0,b-4,0,3,1);line(0,2,4,3,11,1)}else plate(7,b-7,7,2,4)
 return}
 let big=k===23||k===19,r=big?5:3
 Y+=big?12:0
 if([0,2,17].includes(k)){Y-=5;plate(0,6,15,6,2);for(let i=-1;i<=1;i++)ring(i*9,6,k===17?6:4,4)}
 else for(let j of [-1,1])leg(j*5,Y-4,j*(7+m),j*6+3,r,j<0?2:4)
 plate(0,Y,7+r,5+r,C,.18);plate(-7,Y+4,4,8,3);vent(-8,Y,3)
 let h=Y+7+r
 if(k===22){plate(2,h,5,6,3);plate(2,h+3,6,3,14);eye(5,h,2)}
 else{plate(3,h,7,5,k===19?10:3);eye(6,h,3)}
 let x=15+q*4,y=Y-2+q*3
 rod(-2,Y+2,4,Y-5,r,3);rod(4,Y-5,x,y,r-1,4);ring(-2,Y+2,r+2,C)
 if(big){plate(-9,Y+6,6,7,10);vent(-12,Y+4,3);line(-3,Y-6,6,Y-6,11)}
 if(k===22){plate(-6,Y+4,4,5,10);line(-8,Y+5,-4,Y+5,12);plate(8,Y-6,4,2,2)}
 if(k===14){eye(6,h,4);rod(-6,h+1,-9,h+10,1,4)}
 if(k===12){rod(0,Y-4,6,Y-9,1,10);plate(8,Y-9,5,2,14)}
 switch(k){
 case 0:spike(x-4,y,x+12,y,6,4);for(let i=0;i<3;i++)line(x+i*3-2,y-3+i,x+i*3,y+3-i,2);break
 case 1:for(let i=0;i<10;i++){let b=i*.628+t*.3;line(x,y,x+10*Math.cos(b),y+10*Math.sin(b),5,1)}ring(x,y,8,4);break
 case 2:rod(13,3,13,30,1,10);line(13,3+t*4,28,3+t*4,6,1);break
 case 3: case 9:plate(x,y,6,k===9?10:5,10);plate(x+6,y,2,8,4);break
 case 4:spike(x,y,x+10,y+6,3,14);dot(x+11,y+7,22);break
 case 12:case 14:ring(-7,h+2,8,k===12?10:4);ring(6,h,4,10);dot(6,h,20);break
 case 15:rod(x,y,x+5,h+6,2,14);spike(x+5,h+6,x+11,y-6,4,4);break
 case 17:ring(12,9,9,4);break
 default:plate(x,y,9,r,3);plate(x+8,y,2,r+1,4);vent(x-5,y-2,3);if(k===19||big)ring(-6,Y+7,7,10)
 }}
const turret=new PNG({width:66,height:64})
a=new Int16Array(W*H).fill(-1)
plate(0,5,21,5,3);plate(0,14,12,8,4);vent(-6,13,5)
for(let z of [-1,1]){rod(z*5,19,z*17,4,2,10);ring(z*17,4,3)}
plate(0,22,10,5,3);plate(-2,33,13,10,4);plate(-14,34,10,4,3);plate(-21,34,3,6,4)
plate(10,36,6,9,10);vent(7,36,3);ring(2,35,7,3);ring(2,35,4,14);dot(2,35,22)
for(let j=0;j<64;j++)for(let i=0;i<66;i++){let c=a[(31+j)*128+31+i];if(c>=0)palette[c].copy(turret.data,(j*66+i)*4)}
fs.writeFileSync(__dirname+'/../art/sentry16.png',PNG.sync.write(turret))
for(k=0;k<29;k++)for(f=0;f<4;f++){
 a=new Int16Array(W*H).fill(-1);draw();finish()
 for(let p=0;p<a.length;p++)if(a[p]>=0)palette[a[p]].copy(sheet.data,4*((k*H+Math.floor(p/W))*sheet.width+f*W+p%W))
}
fs.writeFileSync(__dirname+'/../art/cast16.png',PNG.sync.write(sheet))
