#version 120

uniform vec4 lightPosition;			// object space
uniform vec3 eyePosition;			// object space
uniform mat4 worldViewProjMatrix;
uniform mat4 texWorldViewProjMatrix0;
uniform mat4 texWorldViewProjMatrix1;
uniform mat4 texWorldViewProjMatrix2;

attribute vec4 position;
attribute vec3 normal;
attribute vec2 uv0;

varying vec3 vUv;
varying vec3 vLightDir;
varying vec3 vLookDir;
varying vec3 vHalfAngle;
varying vec4 vLightPosition0;
varying vec4 vLightPosition1;
varying vec4 vLightPosition2;
varying vec3 vNormal;

void main()
{
	// calculate output position
	gl_Position = worldViewProjMatrix * position;

	// main uv's unchanged
	vUv.xy = uv0;
	vUv.z = gl_Position.z;

	// calculate tangent space light vector
	//Get object space light direction
	vLightDir = normalize(lightPosition.xyz - (position * lightPosition.w).xyz);

	// Calculate half-angle in tangent space
	vec3 eyeDir = normalize(eyePosition - position.xyz);
	vHalfAngle = normalize(eyeDir + vLightDir);
	vLookDir = -eyeDir;

	// Calculate the position of vertex in light space
	vLightPosition0 = texWorldViewProjMatrix0 * position;
	vLightPosition1 = texWorldViewProjMatrix1 * position;
	vLightPosition2 = texWorldViewProjMatrix2 * position;

	vNormal = normal; //THESE ARE IN WORLD SPACE ALREADY... except for wheels. yeah.
}