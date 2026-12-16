/*!
 * @brief チェッカーボードワイプ
 */

cbuffer cb : register(b0)
{
    float4x4 mvp; // MVP行列
    float4 mulColor; // 乗算カラー
};

cbuffer NagaCB : register(b1)
{
    float negaRate; // ネガポジ反転率
};

struct VSInput
{
    float4 pos : POSITION;
    float2 uv : TEXCOORD0;
};

struct PSInput
{
    float4 pos : SV_POSITION;
    float2 uv : TEXCOORD0;
};

Texture2D<float4> colorTexture : register(t0); // カラーテクスチャ
sampler Sampler : register(s0);

PSInput VSMain(VSInput In)
{
    PSInput psIn;
    psIn.pos = mul(mvp, In.pos);
    clip(psIn.pos.y-0.1f);
    psIn.uv = In.uv;
    
    return psIn;
}

float4 PSMain(PSInput In) : SV_Target0
{
      // 1. UVを5×5に繰り返す
    //fracは小数点を取得する関数
    //float2 uv = frac(float2(In.uv.x * 10, In.uv.y * 3.0f));
    float2 uv = frac(In.uv * 2);

    float4 color = colorTexture.Sample(Sampler, uv);

    // step-1 画像を徐々にネガポジ反転させていく
    float3 negaColor;
    negaColor.x = 1.0f - color.x;
    negaColor.y = 1.0f - color.y;
    negaColor.z = 1.0f - color.z;
    
    float Y = 0.299f * negaColor.r + 0.587 * negaColor.g + 0.114 * negaColor.b;
    float3 mono = float3(Y, Y, Y);

    mono += float3(0.1f, 0.1f, 0.1f);
    mono.r=step(mono.r, 0.5f);
    clip(mono.b - 0.5f);
    mono.b=floor(mono.b);
    
    color.xyz = lerp(color, mono, negaRate);
    return color;
}
