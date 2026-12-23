#include <flutter/runtime_effect.glsl>

// Blur progressivo de uma passada só: forte embaixo, zero em cima.
// O mesmo do Maré, sem o lado de cima.
uniform vec2 u_tela;
uniform float u_raio;  // na borda de baixo, em pixels físicos
uniform float u_faixa; // altura da faixa, em pixels físicos
uniform sampler2D u_textura;

out vec4 cor;

const int AMOSTRAS = 24;
const float ANGULO = 2.39996323;

void main() {
    vec2 p = FlutterFragCoord().xy;
    vec2 uv = p / u_tela;
    #ifdef IMPELLER_TARGET_OPENGLES
    uv.y = 1.0 - uv.y;
    #endif

    // 0 no alto da faixa, 1 no fim da tela.
    float faixa = max(min(u_faixa, u_tela.y), 1.0);
    float t = clamp((p.y - (u_tela.y - faixa)) / faixa, 0.0, 1.0);
    float raio = u_raio * pow(t, 1.5);
    vec4 nitido = texture(u_textura, uv);
    if (raio < 0.15) {
        cor = nitido;
        return;
    }

    // Amostras em espiral, giradas a cada pixel, com peso menor longe do
    // centro: não sobra anel nem ponto repetido.
    float giro = 6.2831853 *
        fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
    vec4 soma = nitido;
    float peso = 1.0;
    for (int i = 1; i <= AMOSTRAS; i++) {
        float f = float(i) / float(AMOSTRAS);
        float a = float(i) * ANGULO + giro;
        vec2 d = vec2(cos(a), sin(a)) * sqrt(f) * raio / u_tela;
        float w = exp(-f * 2.8);
        soma += texture(u_textura, clamp(uv + d, vec2(0.001), vec2(0.999))) * w;
        peso += w;
    }
    cor = mix(nitido, soma / peso, smoothstep(0.0, 0.14, t));
}
