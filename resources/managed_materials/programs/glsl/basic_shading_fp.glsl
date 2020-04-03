#version 120

uniform vec4 invShadowMapSize0;
uniform vec4 invShadowMapSize1;
uniform vec4 invShadowMapSize2;
uniform vec4 pssmSplitPoints;

uniform sampler2D diffuse;
uniform sampler2D specular;
uniform sampler2D damageMap;
uniform sampler2D shadowMap0;
uniform sampler2D shadowMap1;
uniform sampler2D shadowMap2;

uniform vec4 lightDiffuse;
uniform vec4 lightSpecular;
uniform vec4 ambient;

varying vec3 vUv;
varying vec3 vLightDir;
varying vec3 vHalfAngle;
varying vec4 vLightPosition0;
varying vec4 vLightPosition1;
varying vec4 vLightPosition2;
varying vec3 vNormal;

float shadowPCF(sampler2D shadowMap, vec4 shadowMapPos, vec2 offset)
{
	shadowMapPos = shadowMapPos / shadowMapPos.w;
	vec2 uv = shadowMapPos.xy;
	vec3 o = vec3(offset, -offset.x) * 0.3f;

	//return	(shadowMapPos.z <= texture2D(shadowMap, uv.xy).r) ? 1 : 0;
	// Note: We using 2x2 PCF. Good enough and is alot faster.
	float c =	(shadowMapPos.z <= texture2D(shadowMap, uv.xy - o.xy).r) ? 1 : 0; //topleft
	c +=		(shadowMapPos.z <= texture2D(shadowMap, uv.xy + o.xy).r) ? 1 : 0; //bottomright
	c +=		(shadowMapPos.z <= texture2D(shadowMap, uv.xy + o.zy).r) ? 1 : 0; //bottomleft
	c +=		(shadowMapPos.z <= texture2D(shadowMap, uv.xy - o.zy).r) ? 1 : 0; // topright
	return c / 4;
}

// hlsl compatibility
vec4 lit(float NdotL, float NdotH, float m) {
  float ambient = 1.0;	
  float diffuse = max(NdotL, 0.0);
  float specular = (NdotL < 0 || NdotH < 0) ? 0 : pow(NdotH, m);

  return vec4(ambient, diffuse, specular, 1.0);
}

// to put it simply, this does 100% per pixel diffuse lighting
void main()
{
	// calculate shadow
	float shadowing = 0.0f;	
	vec4 splitColour;

#ifdef ENABLE_SHADOWS
	if (vUv.z <= pssmSplitPoints.y)
	{
		splitColour = vec4(0.9, 0, 0, 1);
		shadowing = shadowPCF(shadowMap0, vLightPosition0, invShadowMapSize0.xy);/*0*/
	}
	else if (vUv.z <= pssmSplitPoints.z)
	{
		splitColour = vec4(0, 0.9, 0, 1);
		shadowing = shadowPCF(shadowMap1, vLightPosition1, invShadowMapSize1.xy);/*1*/
	}
	else
	{
		splitColour = vec4(0.9, 0.9, 0, 1);
		shadowing = shadowPCF(shadowMap2, vLightPosition2, invShadowMapSize2.xy);/*2*/
	}
#endif

	// retrieve normalised light vector, expand from range-compressed
	vec3 lightVec = normalize(vLightDir);

	// retrieve half angle and normalise through cube map
	vec3 vHalfAngle = normalize(vHalfAngle);

	// get diffuse colour
	vec4 diffuseColour = texture2D(diffuse, vUv.xy);

	// specular
	vec4 specularColour = texture2D(specular, vUv.xy);
	float shininess = specularColour.w;  
	specularColour.w = 1;

	// calculate lit value.
	vec4 lighting = lit(dot(vNormal, lightVec), dot(vNormal, vHalfAngle), shininess * 52) * (0.3f + 0.7f * shadowing);

	gl_FragColor = (diffuseColour * clamp(ambient + lightDiffuse * lighting.y, 0, 1)) + (lightSpecular * specularColour * lighting.z);

	gl_FragColor.w = diffuseColour.w;
}
