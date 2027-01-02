// Original pixel rigs, in local pixels relative to ground centre. npm install pngjs
const {PNG}=require('pngjs'), fs=require('fs')
const W=128,H=96, sheet=new PNG({width:W*4,height:H*29})
const palette='171525 282536 39394a 4e515c 68717b 899295 b7b9ae ffe1af 492b30 764033 97573a b77549 d49659 213443 315666 548089 84b1ad 682333 c83929 ff772e ffd861 fff2b0 55dbdf'.split(' ').map(h=>Buffer.from(h+'ff','hex'))
let a,k,f
function dot(x,y,c){x=Math.round(x)+64;y=94-Math.round(y);if(x<0||x>=W||y<0||y>=H)throw Error([k,f,x,y]);a[y*W+x]=c}
function line(x,y,u,v,c,r=0){let n=Math.max(Math.abs(u-x),Math.abs(v-y),1);for(let i=0;i<=n;i++)for(let j=-r;j<=r;j++)for(let l=-r;l<=r;l++)if(l*l+j*j<=r*r+.5)dot(x+(u-x)*i/n+l,y+(v-y)*i/n+j,c)}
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
for(const hex of ['175447','249579','56dfa1','b0ffcd','482749','833f72','c36599','ffaaca','271f2b','553235','874535','d47648','f8ac69','ffda95','224573','32759b','74c2d0','bbebde'])palette.push(Buffer.from(hex+'ff','hex'))
function arc(x,y,u,v,b,c){
 for(let i=0;i<20;i++){let t=i/20,z=t+.05;line(x+(u-x)*t,y+(v-y)*t+4*b*t*(1-t),x+(u-x)*z,y+(v-y)*z+4*b*z*(1-z),c)}
}
function sign(x,y,n){
 if(n===10||n===16){line(x-3,y,x+3,y,25,1);line(x,y-3,x,y+3,25,1);dot(x,y,26)}
 else if(n===11||n===18){for(let j of [-3,1]){line(x-4,y+j,x,y+j+3,20,1);line(x,y+j+3,x+4,y+j,20,1)}}
 else{line(x-3,y+3,x+3,y+3,7);line(x-3,y+3,x-3,y,7);line(x+3,y+3,x+3,y,7);line(x-3,y,x,y-3,7);line(x+3,y,x,y-3,7)}
}
function visor(x,y,c=20){
 plate(x,y,6,4,2);line(x-4,y,x+4,y,0,1)
 for(let s of [-1,1]){line(x+2*s,y,x+4*s,y+1,c);line(x+2*s,y-1,x+3*s,y-1,c);dot(x+3*s,y,21)}
}
function tread(y,w){
 plate(0,y,w,5,2);for(let i=-w+5;i<=w-4;i+=8)ring(i,y,3,4)
 for(let i=-w+3;i<w-1;i+=4)line(i,y-4,i+1,y-4,4)
}
function crew(n){
 let t=f===1?1:0,s=f===2?-1:f===3?1:0,m=t?3:-3,b=21+t-2*Math.abs(s),x=15+s*5
 let C=[10,18,3,11,18,28,10,18,14,4,24,11,4,14,10,4,24,14,10,4][n]
 if([3,4,5,10,11].includes(n)){
 b=15+t*2
 if(n===3){for(let i=0;i<4;i++){plate(-7-i*4,b-i*2,4,5,i%2?2:11,.25)}spike(-18,b-5,-24,b-13,3,11)
 for(let j of [0,1]){let h=b+9+j*5-t*6;spike(-4,b+4,-19+j*6,h,4,5);line(-5,b+4,-16+j*6,h-1,2)}
 for(let i=0;i<3;i++){rod(-7+i*5,b-2,-10+i*5,b-7,1);line(-10+i*5,b-7,-11+i*5,b-12,5)}
 }else{
 for(let z of [-1,1]){rod(0,b,14*z,b+4,1);plate(15*z,b+5,6,3,C);line(9*z,b+9,21*z,b+9,6);line(15*z,b+1,15*z,b-3-t,22,1)}
 }
 plate(0,b,8,7,C,.1);visor(5,b,n===10?25:n===5?30:20)
 if(n===4){for(let z of [-1,1])spike(z*9,b-1,z*14+s*6,b-11,4,4);spike(0,b+6,-7,b+16,3,18)}
 if(n===5){plate(10,b-7,12,2,4);plate(24,b-7,3,2,3);plate(12,b-3,4,2,28);dot(16,b-3,30);line(-6,b+4,-9,b+14,4);ring(-9,b+14,2,28)}
 if(n===10||n===11){plate(-3,b+1,6,7,2);sign(-3,b+1,n);plate(0,b-8,3,2,4);line(0,b-10,0,b-13-t,n===10?25:20,1)}
 return}
 if(n===2){for(let z of [-1,1])leg(10*z,13,z*11+m,13*z,2,4)
 rod(-10,14,-19,20+t,1);plate(0,16+t,14,6,3,-.25)
 for(let i=-1;i<=1;i++)spike(i*7,20+t,i*7-4,26+t,3,18)
 plate(15,16+s,7,5,3);eye(19,17+s,3);plate(21,13+s,4,2,3);for(let i of [19,22])line(i,12+s,i,10+s,7);return}
 let tank=[12,13,14,15,17,19].includes(n)
 if([9,13,16,17].includes(n)){tread(5,16);b=17+t}
 else if(n===1||n===8){for(let j of [-2,-1,1,2])leg(j*3,14,j*9+m,j*7,2,4);b=18+t}
 else for(let j of [-1,1])leg(j*5,b-4,j*(7+m),j*7+2,tank?4:3,j<0?2:4)
 arc(-10,b,-2,b+6,12,0);arc(-11,b,-3,b+6,12,5)
 plate(-9,b+1,5,8,3);plate(-10,b+1,3,5,n===16?24:10);vent(-12,b-1,2)
 plate(1,b,8,7,C,.15);plate(4,b+7,7,5,4,-.18);visor(6,b+6,n===8?22:20)
 line(0,b+11,8,b+11,7);ring(-4,b,4,C)
 if(tank){
 let w=n===19?9:7,h=n===17?10:15
 for(let j of n===19?[-10,11]:[12+s*2]){
 plate(j,h,w,h,3,-.08);plate(j,h,w-2,h-2,C,-.08);sign(j,h+3,n)
 for(let d=-4;d<=2;d+=5)line(j+d,3,j+d+3,7,11,1)}
 if(n===13)spike(16,7,26,5,5,4)
 if(n===14)ring(-8,b+8,7,10)
 if(n===15){rod(-7,b+3,-12,b+18,2);plate(-12,b+18,10,4,4);vent(-17,b+16,4)}
 if(n===17)ring(-11,9,9,14)
 return}
 if(n===16||n===18){plate(-4,b+1,6,6,2);sign(-4,b+1,n)
 if(n===18){rod(-10,7,-10,44,1);for(let i=0;i<14;i++)line(-11-i,42-t*(i%3),-11-i,30-i%4,18);sign(-17,37,n)}
 else{arc(-8,b+6,3,b+12,9,25);plate(14,b,4,6,24);sign(14,b,10)}
 return}
 rod(-3,b,5,b-5,2);rod(5,b-5,x,b,2,4)
 if(n===0){plate(x,b,5,6,3);for(let j=0;j<4;j++)plate(x+4+j*3,b,2,5-j,4,-.35);dot(x+15,b,7)}
 if(n===1){for(let i=0;i<14;i++){let v=i*.449+t*.23;line(x,b,x+11*Math.cos(v),b+11*Math.sin(v),6,1)}ring(x,b,10,4);ring(x,b,5,18)}
 if(n===6){plate(x,b,11,3,4);plate(x+11,b,3,4,3);vent(x-3,b-2,3);line(-2,b+6,-13,b-10,18,2)}
 if(n===7){plate(x,b,6,4,3);plate(x+6,b,3,5,10);line(x+9,b,x+11,b,19,1);if(s>0)spike(x+12,b,x+22,b+3,4,19)}
 if(n===8){for(let z of [-1,1]){rod(x,b,x+4,b+z*6,1);ring(x+5,b+z*6,3,14)}line(x+5,b+5,x+8,b,22);line(x+8,b,x+5,b-5,22)}
 if(n===9){rod(-5,b+6,13,b+15,4,3);plate(13,b+15,4,6,10,-.45);ring(-4,b+6,6,4)}
}
function hero(w,i){
 let t=[0,1,0,1,0,-2,-3,-1,1,-1][i],b=24+t,h=b+13,p=i===7?-1:i===8?1:0
 for(let z of [1,-1]){
 let m=[6,1,-7,-2,7,9,7,9,10,8][i]*z,foot=i===4&&z===1?10:1
 let knee=m*.5+3+(foot>2?4:0)
 rod(z*2,b-6,knee,10+foot*.6,3,z===1?3:14);rod(knee,10+foot*.6,m,foot+3,2,z===1?3:14)
 plate(m+1,foot+1,4,2,2);line(m-2,foot+3,m+1,foot+3,10)
 }
 plate(0,b,7,9,10,.16);plate(3,b+1,4,7,11,.16);plate(-1,b-6,7,2,2);dot(3,b-6,7)
 plate(2,h,6,6,34);line(7,h+1,7,h-1,31);dot(6,h+1,21);line(5,h-3,8,h-3,33)
 for(let j=0;j<13;j++){let x=j-5;line(x,h+6+Math.round(Math.sin(j*.7)),x,h+(j<5?-2:j<9?2:4),32)}
 line(-4,h+4,2,h+6,33);line(-3,h+1,7,h+4,2,1);plate(5,h+4,4,2,14);line(5,h+5,7,h+5,22)
 line(3,h+1,7,h+1,31);line(6,h,7,h,31);dot(5,h,7);dot(6,h+1,0);line(7,h-2,9,h-2,35);line(4,h-4,7,h-4,32)
 line(-3,h+3,-2,h-1,31,1);line(0,h+3,1,h+1,32,1);line(-3,h+6,3,h+7,34)
 plate(1,h-5,7,2,18);line(-3,h-5,6,h-5,19)
 for(let j=0;j<14;j++){let y=h-5+Math.round(2*Math.sin((j+i)*.4))-Math.floor(j/4);line(-5-j,y,-5-j,y-2,18);dot(-5-j,y,19)}
 let x=i===6?10:11+p*6,y=i===6?b+7:b-3+(p<0?9:p>0?4:0)
 rod(-4,b+4,-5,b-2,3,10);rod(-5,b-2,x,y,2,3);plate(-4,b+4,4,4,10);line(-6,b+5,-2,b+5,12)
 line(-4,b+3,-1,b+3,12);line(-6,b,-4,b-3,9);dot(-4,b+1,7)
 if(w===2||i===6){plate(x,y,4,4,4);plate(x+2,y,2,3,10);return}
 let u=x+(p===1?16:p===-1?-6:9),v=y+(p===1?2:p===-1?16:10)
 if(w===4){plate(x+4,y,8,4,3);ring(x+8,y,4,14);dot(x+8,y,22)}
 else {rod(x,y,u,v,1,4)
 if(w===0)spike(u,v,u+8,v+4,2,15)
 else if(w===1){plate(u,v,6,5,4);line(u-4,v+2,u+4,v+2,12)}
 else {ring(u,v,5,4);line(u,v,u+5,v+5,0,2);line(u-4,v+1,u-2,v+4,6)}}
 plate(x,y,2,2,2)
}
function atlas(name,cols,rows,fn){
 let out=new PNG({width:W*cols,height:H*rows})
 for(k=0;k<rows;k++)for(f=0;f<cols;f++){
 a=new Int16Array(W*H).fill(-1);fn(k,f)
 for(let i=0;i<a.length;i++)if(a[i]>=0)palette[a[i]].copy(out.data,4*((k*H+Math.floor(i/W))*out.width+f*W+i%W))
 }
 fs.writeFileSync(__dirname+'/../art/'+name+'.png',PNG.sync.write(out))
}
atlas('crew20',4,20,crew)
atlas('mechanic',10,5,hero)
