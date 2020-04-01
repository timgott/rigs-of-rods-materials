#version 120

varying vec2 depth;
varying vec2 uv;

uniform sampler2D alphaMap;

void main()
{
	float finalDepth = depth.x / depth.y;
    float trans = texture2D(alphaMap, uv).w;
	gl_FragColor = vec4(finalDepth, finalDepth, finalDepth, trans);

    if (trans < 0.5)
    {
        discard;
    }
}