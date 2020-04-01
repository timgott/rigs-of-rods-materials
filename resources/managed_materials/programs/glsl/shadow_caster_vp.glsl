#version 120

uniform mat4 wvpMat;

attribute vec4 vertex;
attribute vec2 uv0;

varying vec2 depth;
varying vec2 uv;

void main()
	{
	gl_Position = wvpMat * vertex;
	depth.x = gl_Position.z;
	depth.y = gl_Position.w;
	gl_Position.z = max(gl_Position.z, 0);
	uv = uv0;
}