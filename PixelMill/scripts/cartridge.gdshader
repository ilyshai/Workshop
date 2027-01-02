shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D frame : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 shadow : source_color;
uniform vec4 light_ink : source_color;
uniform bool playing;
uniform bool wet_floor;
uniform bool hud = true;
void fragment(){
    vec2 grid = vec2(480.,270.);
    vec2 cell = floor(SCREEN_UV*grid);
    vec2 uv = (cell+.5)/grid;
    vec3 c = texture(frame,uv).rgb;
    float depth=uv.y*540.-394.;
    if(playing && wet_floor && depth>2. && depth<65.){
        float ripple=sin(cell.y*12.7+floor(cell.x/32.))*2.;
        vec2 mirror=vec2(uv.x+ripple/960.,(394.-depth*1.55)/540.);
        float wet=smoothstep(.16,.42,dot(c,vec3(.3,.5,.2)));
        c=mix(c,texture(frame,mirror).rgb,.25*wet*(1.-depth/65.));
    }
    float y = dot(c,vec3(.299,.587,.114));
    float chroma = max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b));
    vec3 tint=mix(shadow.rgb,light_ink.rgb,smoothstep(.08,.72,y));
    if(playing) c+=(tint-.39)*.085*smoothstep(.01,.20,y)*(1.-chroma);
    if(!playing || (hud && SCREEN_UV.y>.83)) c=texture(frame,SCREEN_UV).rgb;
    COLOR=vec4(c,1.);
}
