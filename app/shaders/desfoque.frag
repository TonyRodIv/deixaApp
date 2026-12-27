#include <flutter/runtime_effect.glsl>

// Blur progressivo de uma passada só: forte num lado da faixa, zero no outro.
uniform vec2 u_tela;
uniform float u_raio;  // no lado forte, em pixels físicos
uniform float u_faixa; // altura da faixa, em pixels físicos
uniform float u_topo;  // onde a faixa começa. Negativo: encosta no fim da tela
uniform float u_cima;  // 1: o lado forte é o de cima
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

    // 0 no lado fraco da faixa, 1 no lado forte.
    float faixa = max(min(u_faixa, u_tela.y), 1.0);
    float topo = u_topo < 0.0 ? u_tela.y - faixa : u_topo;
    float t = clamp((p.y - topo) / faixa, 0.0, 1.0);
    if (u_cima > 0.5) t = 1.0 - t;
    // A mesma curva do fade: os dois crescem juntos.
    float raio = u_raio * t * t * (3.0 - 2.0 * t);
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
