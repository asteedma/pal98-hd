cbuffer Params : register(b0, space3)
{
    int _113_u_mode : packoffset(c0);
    int _113_u_step : packoffset(c0.y);
    int _113_u_color : packoffset(c0.z);
    int _113_u_scale : packoffset(c0.w);
    int _113_u_tint : packoffset(c1);
    int _113_u_light : packoffset(c1.y);
    int _113_u_nlights : packoffset(c1.z);
    int _113_u_uiOn : packoffset(c1.w);
    float4 _113_u_focus : packoffset(c2);
    float4 _113_u_ambient : packoffset(c3);
    float4 _113_u_keyDir : packoffset(c4);
    float4 _113_u_lightPos[8] : packoffset(c5);
    float4 _113_u_lightCol[8] : packoffset(c13);
    float4 _113_u_shaftA[3] : packoffset(c21);
    float4 _113_u_shaftB[3] : packoffset(c24);
    float4 _113_u_shaftC[3] : packoffset(c27);
    float4 _113_u_patchO[3] : packoffset(c30);
    float4 _113_u_patchUV[3] : packoffset(c33);
    float4 _113_u_patchC[3] : packoffset(c36);
    float4 _113_u_counts : packoffset(c39);
    float4 _113_u_rays : packoffset(c40);
    float4 _113_u_raysC : packoffset(c41);
    float4 _113_u_fx : packoffset(c42);
    float4 _113_u_fx2 : packoffset(c43);
    float4 _113_u_fx3 : packoffset(c44);
    float4 _113_u_fxTint : packoffset(c45);
    float4 _113_u_safe : packoffset(c46);
    float4 _113_u_amb : packoffset(c47);
    float4 _113_u_feather : packoffset(c48);
};

Texture2D<float4> u_hd : register(t3, space2);
SamplerState _u_hd_sampler : register(s3, space2);
Texture2D<float4> u_index : register(t0, space2);
SamplerState _u_index_sampler : register(s0, space2);
Texture2D<float4> u_palette : register(t1, space2);
SamplerState _u_palette_sampler : register(s1, space2);
Texture2D<float4> u_gbuf : register(t4, space2);
SamplerState _u_gbuf_sampler : register(s4, space2);
Texture2D<float4> u_paletteTo : register(t2, space2);
SamplerState _u_paletteTo_sampler : register(s2, space2);
Texture2D<float4> u_ui : register(t5, space2);
SamplerState _u_ui_sampler : register(s5, space2);

static float4 gl_FragCoord;
static float4 o_color;
static float2 v_texCoord;

struct SPIRV_Cross_Input
{
    float2 v_texCoord : TEXCOORD0;
    float4 gl_FragCoord : SV_Position;
};

struct SPIRV_Cross_Output
{
    float4 o_color : SV_Target0;
};

float mod(float x, float y)
{
    return x - y * floor(x / y);
}

float2 mod(float2 x, float2 y)
{
    return x - y * floor(x / y);
}

float3 mod(float3 x, float3 y)
{
    return x - y * floor(x / y);
}

float4 mod(float4 x, float4 y)
{
    return x - y * floor(x / y);
}

uint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)
{
    uint2 ret;
    Tex.GetDimensions(Level, ret.x, ret.y, Param);
    return ret;
}

int3 entry(Texture2D<float4> palette, SamplerState _palette_sampler, int index)
{
    return int3((palette.Load(int3(int2(index, 0), 0)).xyz * 255.0f) + 0.5f.xxx);
}

bool hdIsFlat(float4 c)
{
    bool _684 = c.w > 0.550000011920928955078125f;
    bool _690;
    if (_684)
    {
        _690 = c.w < 0.64999997615814208984375f;
    }
    else
    {
        _690 = _684;
    }
    bool _703;
    if (!_690)
    {
        bool _696 = c.w > 0.819999992847442626953125f;
        bool _702;
        if (_696)
        {
            _702 = c.w < 0.89999997615814208984375f;
        }
        else
        {
            _702 = _696;
        }
        _703 = _702;
    }
    else
    {
        _703 = _690;
    }
    return _703;
}

bool hdIsSprite(float4 c)
{
    bool _673 = c.w > 0.699999988079071044921875f;
    bool _679;
    if (_673)
    {
        _679 = c.w < 0.819999992847442626953125f;
    }
    else
    {
        _679 = _673;
    }
    return _679;
}

float4 softenSpriteEdge(int2 pos, float4 c)
{
    int rad = int(clamp(floor(_113_u_feather.x + 0.5f), 0.0f, 3.0f));
    bool _716 = rad <= 0;
    bool _723;
    if (!_716)
    {
        _723 = c.w <= 0.5f;
    }
    else
    {
        _723 = _716;
    }
    bool _730;
    if (!_723)
    {
        float4 param = c;
        _730 = hdIsFlat(param);
    }
    else
    {
        _730 = _723;
    }
    if (_730)
    {
        return c;
    }
    uint _738_dummy_parameter;
    int2 hi = int2(spvTextureSize(u_hd, uint(0), _738_dummy_parameter)) - int2(1, 1);
    float4 param_1 = c;
    bool cs = hdIsSprite(param_1);
    bool near = false;
    for (int dy = -1; (dy <= 1) && (!near); dy++)
    {
        for (int dx = -1; dx <= 1; dx++)
        {
            if ((dx == 0) && (dy == 0))
            {
                continue;
            }
            float4 n = u_hd.Load(int3(clamp(pos + int2(dx, dy), int2(0, 0), hi), 0));
            float4 param_2 = n;
            if (hdIsFlat(param_2))
            {
                continue;
            }
            float4 param_3 = n;
            if (hdIsSprite(param_3) != cs)
            {
                near = true;
                break;
            }
        }
    }
    if (!near)
    {
        return c;
    }
    float sigma = float(rad) * 0.550000011920928955078125f;
    float k = 1.0f / ((2.0f * sigma) * sigma);
    float3 sumS = 0.0f.xxx;
    float3 sumB = 0.0f.xxx;
    float wS = 0.0f;
    float wB = 0.0f;
    int _829 = -rad;
    for (int dy_1 = _829; dy_1 <= rad; dy_1++)
    {
        int _840 = -rad;
        for (int dx_1 = _840; dx_1 <= rad; dx_1++)
        {
            int2 q = clamp(pos + int2(dx_1, dy_1), int2(0, 0), hi);
            float4 n_1 = u_hd.Load(int3(q, 0));
            float4 param_4 = n_1;
            if (hdIsFlat(param_4))
            {
                continue;
            }
            float w = exp((-float((dx_1 * dx_1) + (dy_1 * dy_1))) * k);
            float4 param_5 = n_1;
            if (hdIsSprite(param_5))
            {
                sumS += (n_1.xyz * w);
                wS += w;
            }
            else
            {
                float3 rgb = n_1.xyz;
                if (n_1.w <= 0.5f)
                {
                    int ix = int((u_index.Load(int3(q / _113_u_scale.xx, 0)).x * 255.0f) + 0.5f);
                    int param_6 = ix;
                    rgb = float3(entry(u_palette, _u_palette_sampler, param_6)) / 255.0f.xxx;
                }
                sumB += (rgb * w);
                wB += w;
            }
        }
    }
    if ((wS <= 0.0f) || (wB <= 0.0f))
    {
        return c;
    }
    return float4((sumS + sumB) / (wS + wB).xxx, c.w);
}

float3 patches(float2 P, float3 N)
{
    float3 add = 0.0f.xxx;
    for (int i = 0; i < 3; i++)
    {
        if (float(i) >= _113_u_counts.y)
        {
            break;
        }
        float2 O = _113_u_patchO[i].xy;
        float2 U = _113_u_patchUV[i].xy;
        float2 V = _113_u_patchUV[i].zw;
        float2 D = P - O;
        float det = (U.x * V.y) - (U.y * V.x);
        if (abs(det) < 1.0f)
        {
            continue;
        }
        float s = ((D.x * V.y) - (D.y * V.x)) / det;
        float t = ((U.x * D.y) - (U.y * D.x)) / det;
        if ((((s < 0.0f) || (s > 1.0f)) || (t < 0.0f)) || (t > 1.0f))
        {
            continue;
        }
        float edge = ((smoothstep(0.0f, 0.070000000298023223876953125f, s) * smoothstep(1.0f, 0.930000007152557373046875f, s)) * smoothstep(0.0f, 0.0500000007450580596923828125f, t)) * smoothstep(1.0f, 0.89999997615814208984375f, t);
        float fs = frac(s * _113_u_patchO[i].z);
        float ft = frac(t * _113_u_patchO[i].w);
        float bar = ((smoothstep(0.0f, 0.100000001490116119384765625f, fs) * smoothstep(1.0f, 0.89999997615814208984375f, fs)) * smoothstep(0.0f, 0.100000001490116119384765625f, ft)) * smoothstep(1.0f, 0.89999997615814208984375f, ft);
        add += ((_113_u_patchC[i].xyz * edge) * (0.180000007152557373046875f + (0.819999992847442626953125f * bar)));
    }
    return add * smoothstep(0.25f, 0.60000002384185791015625f, N.y);
}

float3 lit(float3 albedo, float4 hd, int2 pos)
{
    bool isMap = hd.w > 0.89999997615814208984375f;
    float4 g = u_gbuf.Load(int3(pos, 0));
    float3 _975;
    if (isMap)
    {
        _975 = normalize((g.xyz * 2.0f) - 1.0f.xxx);
    }
    else
    {
        _975 = float3(0.0f, 0.0f, 1.0f);
    }
    float3 N = _975;
    float _989;
    if (isMap)
    {
        _989 = g.w;
    }
    else
    {
        _989 = _113_u_focus.x;
    }
    float depth = _989;
    float3 light = _113_u_ambient.xyz + (1.0f.xxx * (_113_u_ambient.w * max(0.0f, dot(N, normalize(_113_u_keyDir.xyz)))));
    float3 P = float3(float2(pos), depth * 300.0f);
    for (int i = 0; i < 8; i++)
    {
        if (i >= _113_u_nlights)
        {
            break;
        }
        float3 V = _113_u_lightPos[i].xyz - P;
        float3 L = normalize(float3(V.x, -V.y, V.z));
        float att = clamp(1.0f - (length(V.xy) / _113_u_lightPos[i].w), 0.0f, 1.0f);
        float fl = 1.0f + (_113_u_lightCol[i].w * ((sin((_113_u_focus.w * 9.0f) + (float(i) * 1.7000000476837158203125f)) * 0.60000002384185791015625f) + (sin((_113_u_focus.w * 23.0f) + float(i)) * 0.4000000059604644775390625f)));
        light += ((((_113_u_lightCol[i].xyz * fl) * att) * att) * (0.3499999940395355224609375f + (0.64999997615814208984375f * max(0.0f, dot(N, L)))));
    }
    if (isMap)
    {
        float2 param = float2(pos);
        float3 param_1 = N;
        light += patches(param, param_1);
    }
    return albedo * light;
}

float3 litMax(float2 P, float R)
{
    float3 m = max(_113_u_ambient.xyz, 0.0f.xxx) + max(_113_u_ambient.w, 0.0f).xxx;
    for (int i = 0; i < 8; i++)
    {
        if (i >= _113_u_nlights)
        {
            break;
        }
        float att = clamp(1.0f - ((length(_113_u_lightPos[i].xy - P) - R) / _113_u_lightPos[i].w), 0.0f, 1.0f);
        m += (((max(_113_u_lightCol[i].xyz, 0.0f.xxx) * (1.0f + abs(_113_u_lightCol[i].w))) * att) * att);
    }
    for (int i_1 = 0; i_1 < 3; i_1++)
    {
        if (float(i_1) >= _113_u_counts.y)
        {
            break;
        }
        float2 O = _113_u_patchO[i_1].xy;
        float2 U = _113_u_patchUV[i_1].xy;
        float2 V = _113_u_patchUV[i_1].zw;
        float2 lo = ((O + min(U, 0.0f.xx)) + min(V, 0.0f.xx)) - R.xx;
        float2 hi = ((O + max(U, 0.0f.xx)) + max(V, 0.0f.xx)) + R.xx;
        bool _1257 = all(bool2(P.x >= lo.x, P.y >= lo.y));
        bool _1264;
        if (_1257)
        {
            _1264 = all(bool2(P.x <= hi.x, P.y <= hi.y));
        }
        else
        {
            _1264 = _1257;
        }
        if (_1264)
        {
            m += max(_113_u_patchC[i_1].xyz, 0.0f.xxx);
        }
    }
    return m;
}

float hash12(float2 p)
{
    return frac(sin(dot(p, float2(127.09999847412109375f, 311.70001220703125f))) * 43758.546875f);
}

float3 shafts(float2 P)
{
    float3 add = 0.0f.xxx;
    float _323;
    for (int i = 0; i < 3; i++)
    {
        if (float(i) >= _113_u_counts.x)
        {
            break;
        }
        float2 A = _113_u_shaftA[i].xy;
        float2 AB = _113_u_shaftA[i].zw - _113_u_shaftA[i].xy;
        float t = dot(P - A, AB) / max(dot(AB, AB), 1.0f);
        if ((t < 0.0f) || (t > 1.0f))
        {
            continue;
        }
        float2 Q = A + (AB * t);
        float w = lerp(_113_u_shaftB[i].x, _113_u_shaftB[i].y, t) * 0.5f;
        float d = length(P - Q);
        float edge = 1.0f - smoothstep(w * 0.449999988079071044921875f, w, d);
        if (edge <= 0.0f)
        {
            continue;
        }
        float2 nrm = normalize(float2(-AB.y, AB.x));
        float s = dot(P - Q, nrm) / w;
        float streak = 0.7200000286102294921875f + ((0.2800000011920928955078125f * sin((s * 7.0f) + 1.2999999523162841796875f)) * sin((s * 3.099999904632568359375f) + (_113_u_focus.w * 0.25f)));
        float fall = (smoothstep(0.0f, 0.100000001490116119384765625f, t) * (1.0f - (0.550000011920928955078125f * t))) * smoothstep(1.0f, 0.85000002384185791015625f, t);
        float2 S = P - _113_u_safe.xy;
        float2 dp = S + float2(sin((_113_u_focus.w * 0.4000000059604644775390625f) + (S.y * 0.00999999977648258209228515625f)) * 6.0f, (-_113_u_focus.w) * 7.0f);
        float2 param = floor(dp / 9.0f.xx);
        float h = hash12(param);
        float2 param_1 = floor(dp / 9.0f.xx) + 7.099999904632568359375f.xx;
        float2 param_2 = floor(dp / 9.0f.xx) + 3.7000000476837158203125f.xx;
        float2 cc = (float2(hash12(param_1), hash12(param_2)) * 5.0f) + 2.0f.xx;
        float dot_ = 1.0f - smoothstep(0.60000002384185791015625f, 1.7999999523162841796875f, length(mod(dp, 9.0f.xx) - cc));
        if (h > 0.98500001430511474609375f)
        {
            _323 = dot_ * 0.89999997615814208984375f;
        }
        else
        {
            _323 = 0.0f;
        }
        float dust = _323;
        add += (((_113_u_shaftC[i].xyz * edge) * fall) * (streak + dust));
    }
    return add;
}

float3 sunrays(float2 P)
{
    if (_113_u_rays.w <= 0.0f)
    {
        return 0.0f.xxx;
    }
    float2 d = _113_u_rays.xy;
    float2 n = float2(-d.y, d.x);
    float2 S = P - _113_u_safe.xy;
    float u = dot(S, n) + (_113_u_focus.w * 6.0f);
    float k = floor(u / _113_u_rays.z);
    float fu = frac(u / _113_u_rays.z);
    float2 param = float2(k, 3.099999904632568359375f);
    float h = hash12(param);
    float w = _113_u_raysC.w * (0.5f + h);
    float band = smoothstep(0.5f - (w * 0.5f), 0.5f - (w * 0.1500000059604644775390625f), fu) * (1.0f - smoothstep(0.5f + (w * 0.1500000059604644775390625f), 0.5f + (w * 0.5f), fu));
    uint _436_dummy_parameter;
    float fade = 1.0f - (0.75f * smoothstep(0.0f, 1.0f, P.y / float(int2(spvTextureSize(u_hd, uint(0), _436_dummy_parameter)).y)));
    float along = 0.64999997615814208984375f + (0.3499999940395355224609375f * sin(((dot(S, d) / 260.0f) + (h * 6.280000209808349609375f)) + (_113_u_focus.w * 0.1500000059604644775390625f)));
    band *= along;
    return (((_113_u_raysC.xyz * band) * (0.3499999940395355224609375f + (0.64999997615814208984375f * h))) * fade) * _113_u_rays.w;
}

int3 toward(int3 from, int3 to, int limit)
{
    return from + clamp(to - from, (-limit).xxx, limit.xxx);
}

void frag_main()
{
    int2 spos = int2(gl_FragCoord.xy);
    float2 zpos = _113_u_fx3.xy + (((float2(spos) + 0.5f.xx) - _113_u_fx3.xy) / (1.0f + _113_u_fx2.w).xx);
    uint _1317_dummy_parameter;
    int2 pos = clamp(int2(floor(zpos + _113_u_fx.xy)), int2(0, 0), int2(spvTextureSize(u_hd, uint(0), _1317_dummy_parameter)) - int2(1, 1));
    float2 safeSz = float2(320.0f, 200.0f) * float(_113_u_scale);
    float2 rel = float2(pos) - _113_u_safe.xy;
    bool _1340 = _113_u_amb.x > 0.5f;
    bool _1371;
    if (_1340)
    {
        bool _1345 = rel.x < 0.0f;
        bool _1352;
        if (!_1345)
        {
            _1352 = rel.y < 0.0f;
        }
        else
        {
            _1352 = _1345;
        }
        bool _1361;
        if (!_1352)
        {
            _1361 = rel.x >= safeSz.x;
        }
        else
        {
            _1361 = _1352;
        }
        bool _1370;
        if (!_1361)
        {
            _1370 = rel.y >= safeSz.y;
        }
        else
        {
            _1370 = _1361;
        }
        _1371 = _1370;
    }
    else
    {
        _1371 = _1340;
    }
    bool amb = _1371;
    float3 ambCol = 0.0f.xxx;
    if (amb)
    {
        float2 lo = _113_u_safe.xy + 1.0f.xx;
        float2 hi = (_113_u_safe.xy + safeSz) - 2.0f.xx;
        float2 P = float2(pos) + 0.5f.xx;
        float2 d = max(lo - P, 0.0f.xx) + max(P - hi, 0.0f.xx);
        float2 q = clamp(P, lo, hi) + ((sign(clamp(P, lo, hi) - P) * d) * 0.85000002384185791015625f);
        q = clamp(q, lo, hi);
        float far = clamp(length(d) / (0.449999988079071044921875f * safeSz.y), 0.0f, 1.0f);
        float R = _113_u_amb.z * (0.25f + (1.2000000476837158203125f * far));
        float wsum = 0.0f;
        int _1461;
        float3 _1529;
        for (int r = 0; r < 3; r++)
        {
            float rad = (R * float(r)) * 0.5f;
            if (r == 0)
            {
                _1461 = 1;
            }
            else
            {
                _1461 = 8 * r;
            }
            int n = _1461;
            for (int j = 0; j < 16; j++)
            {
                if (j >= n)
                {
                    break;
                }
                float ang = ((6.283199787139892578125f * float(j)) / float(n)) + (float(r) * 0.4000000059604644775390625f);
                int2 t = int2(clamp(q + (float2(cos(ang), sin(ang)) * rad), lo, hi));
                float4 h2 = u_hd.Load(int3(t, 0));
                int ix = int((u_index.Load(int3(t / _113_u_scale.xx, 0)).x * 255.0f) + 0.5f);
                if (h2.w > 0.5f)
                {
                    _1529 = h2.xyz;
                }
                else
                {
                    int param = ix;
                    _1529 = float3(entry(u_palette, _u_palette_sampler, param)) / 255.0f.xxx;
                }
                ambCol += _1529;
                wsum += 1.0f;
            }
        }
        ambCol /= wsum.xxx;
        ambCol *= lerp(0.920000016689300537109375f, _113_u_amb.y, smoothstep(0.0f, 1.0f, far));
        pos = int2(clamp(q, lo, hi));
    }
    int index = int((u_index.Load(int3(pos / _113_u_scale.xx, 0)).x * 255.0f) + 0.5f);
    float4 hd = u_hd.Load(int3(pos, 0));
    if (!amb)
    {
        int2 param_1 = pos;
        float4 param_2 = hd;
        hd = softenSpriteEdge(param_1, param_2);
    }
    bool useHD = (hd.w > 0.5f) || amb;
    if (amb)
    {
        hd = float4(ambCol, 1.0f);
    }
    int param_3 = index;
    int3 base = entry(u_palette, _u_palette_sampler, param_3);
    int3 _1614;
    if (useHD)
    {
        _1614 = int3((hd.xyz * 255.0f) + 0.5f.xxx);
    }
    else
    {
        _1614 = base;
    }
    int3 color = _1614;
    bool _1631 = (_113_u_light != 0) && useHD;
    bool _1637;
    if (_1631)
    {
        _1637 = hd.w > 0.699999988079071044921875f;
    }
    else
    {
        _1637 = _1631;
    }
    if (_1637)
    {
        float3 albedo = hd.xyz;
        bool _1645 = hd.w > 0.89999997615814208984375f;
        bool _1651;
        if (_1645)
        {
            _1651 = _113_u_focus.y > 0.0f;
        }
        else
        {
            _1651 = _1645;
        }
        if (_1651)
        {
            float d_1 = u_gbuf.Load(int3(pos, 0)).w;
            float r_1 = clamp(abs(d_1 - _113_u_focus.x) * _113_u_focus.y, 0.0f, 10.0f);
            if (r_1 > 0.75f)
            {
                float3 acc = albedo;
                float wsum_1 = 1.0f;
                for (int k = 0; k < 12; k++)
                {
                    float ang_1 = float(k) * 0.52359998226165771484375f;
                    int2 q_1 = pos + int2((float2(cos(ang_1), sin(ang_1)) * r_1) * (((k % 2) == 0) ? 1.0f : 0.550000011920928955078125f));
                    float4 h2_1 = u_hd.Load(int3(q_1, 0));
                    if (h2_1.w > 0.89999997615814208984375f)
                    {
                        acc += h2_1.xyz;
                        wsum_1 += 1.0f;
                    }
                }
                albedo = acc / wsum_1.xxx;
            }
        }
        float3 param_4 = albedo;
        float4 param_5 = hd;
        int2 param_6 = pos;
        float3 c = lit(param_4, param_5, param_6);
        for (int i = 0; i < 8; i++)
        {
            if (i >= _113_u_nlights)
            {
                break;
            }
            float d_2 = length(float2(pos) - _113_u_lightPos[i].xy);
            float r_2 = _113_u_lightPos[i].w * 0.100000001490116119384765625f;
            float fl = 1.0f + (_113_u_lightCol[i].w * sin((_113_u_focus.w * 11.0f) + (float(i) * 2.2999999523162841796875f)));
            c += ((_113_u_lightCol[i].xyz * fl) * ((0.550000011920928955078125f * exp((-(d_2 * d_2)) / (r_2 * r_2))) + (0.119999997317790985107421875f * exp((-(d_2 * d_2)) / ((9.0f * r_2) * r_2)))));
        }
        if (_113_u_focus.z > 0.0f)
        {
            float3 bl = 0.0f.xxx;
            float2 param_7 = float2(pos);
            float param_8 = 41.0f;
            float3 most = litMax(param_7, param_8);
            for (int k_1 = 0; k_1 < 16; k_1++)
            {
                if (all(bool3(most.x < 0.71899998188018798828125f.xxx.x, most.y < 0.71899998188018798828125f.xxx.y, most.z < 0.71899998188018798828125f.xxx.z)))
                {
                    break;
                }
                float ang_2 = float(k_1) * 0.3926999866962432861328125f;
                float rad_1 = ((k_1 % 2) == 0) ? 18.0f : 40.0f;
                int2 q_2 = pos + int2(float2(cos(ang_2), sin(ang_2)) * rad_1);
                float4 h2_2 = u_hd.Load(int3(q_2, 0));
                bool _1877 = h2_2.w > 0.699999988079071044921875f;
                bool _1886;
                if (_1877)
                {
                    float3 _1883 = h2_2.xyz * most;
                    _1886 = any(bool3(_1883.x > 0.71899998188018798828125f.xxx.x, _1883.y > 0.71899998188018798828125f.xxx.y, _1883.z > 0.71899998188018798828125f.xxx.z));
                }
                else
                {
                    _1886 = _1877;
                }
                if (_1886)
                {
                    float3 param_9 = h2_2.xyz;
                    float4 param_10 = h2_2;
                    int2 param_11 = q_2;
                    bl += max(lit(param_9, param_10, param_11) - 0.7200000286102294921875f.xxx, 0.0f.xxx);
                }
            }
            c += ((bl / 16.0f.xxx) * _113_u_focus.z);
        }
        float2 param_12 = float2(pos);
        float2 param_13 = float2(pos);
        float3 sh = clamp(shafts(param_12) + sunrays(param_13), 0.0f.xxx, 1.0f.xxx);
        c = 1.0f.xxx - ((1.0f.xxx - c) * (1.0f.xxx - sh));
        color = int3((clamp(c, 0.0f.xxx, 1.0f.xxx) * 255.0f) + 0.5f.xxx);
    }
    if (_113_u_mode == 1)
    {
        color = (color * _113_u_step.xxx) >> int3(6, 6, 6);
    }
    else
    {
        if (_113_u_mode == 2)
        {
            int param_14 = index;
            int3 delta = entry(u_paletteTo, _u_paletteTo_sampler, param_14) - base;
            int3 _1970;
            if (useHD)
            {
                _1970 = clamp(color + ((delta * _113_u_step.xxx) / int3(31, 31, 31)), int3(0, 0, 0), int3(255, 255, 255));
            }
            else
            {
                int param_15 = index;
                _1970 = ((base * (31 - _113_u_step).xxx) + (entry(u_paletteTo, _u_paletteTo_sampler, param_15) * _113_u_step.xxx)) / int3(31, 31, 31);
            }
            color = _1970;
        }
        else
        {
            if (_113_u_mode == 3)
            {
                int param_16 = _113_u_color;
                int3 param_17 = entry(u_palette, _u_palette_sampler, param_16);
                int3 param_18 = color;
                int param_19 = 4 * _113_u_step;
                color = toward(param_17, param_18, param_19);
            }
            else
            {
                if (_113_u_mode == 4)
                {
                    int param_20 = _113_u_color;
                    int3 param_21 = color;
                    int3 param_22 = entry(u_palette, _u_palette_sampler, param_20);
                    int param_23 = 4 * _113_u_step;
                    color = toward(param_21, param_22, param_23);
                }
                else
                {
                    if ((_113_u_mode == 5) && (index != 79))
                    {
                        int red = (((color.x + color.y) + color.z) / 4) + 64;
                        int3 param_24 = color;
                        int3 param_25 = int3(red, 0, 0);
                        int param_26 = 8 * _113_u_step;
                        color = toward(param_24, param_25, param_26);
                    }
                }
            }
        }
    }
    float3 rgb = float3(color) / 255.0f.xxx;
    if ((((_113_u_fx2.x + _113_u_fx2.y) + _113_u_fx2.z) + _113_u_fxTint.w) > 0.0f)
    {
        float2 d_3 = float2(spos) - _113_u_fx3.xy;
        float dist = length(d_3);
        float lum = dot(rgb, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));
        rgb = lerp(rgb, clamp((_113_u_fxTint.xyz * (lum * 1.35000002384185791015625f)) + (rgb * 0.25f), 0.0f.xxx, 1.0f.xxx), _113_u_fxTint.w.xxx);
        rgb *= (1.0f - (_113_u_fx2.x * lerp(0.550000011920928955078125f, 1.0f, smoothstep(120.0f, 700.0f, dist))));
        if (_113_u_fx2.z > 0.0f)
        {
            float ang_3 = (atan2(d_3.y, d_3.x) * 57.29579925537109375f) / 2.0f;
            float slot = floor(ang_3);
            float t_1 = floor(_113_u_fx3.z * 12.0f);
            float2 param_27 = float2(slot, t_1);
            float n_1 = hash12(param_27);
            float2 param_28 = float2(slot + 17.0f, t_1);
            float w = lerp(0.119999997317790985107421875f, 0.300000011920928955078125f, hash12(param_28));
            float f = abs(frac(ang_3) - 0.5f) * 2.0f;
            float streak = (1.0f - smoothstep(w * 0.5f, w, f)) * step(0.7799999713897705078125f, n_1);
            float safeH = 200.0f * float(_113_u_scale);
            float2 param_29 = float2(slot, t_1 + 3.0f);
            float fade = smoothstep(0.300000011920928955078125f * safeH, 0.64999997615814208984375f * safeH, dist) * (0.60000002384185791015625f + (0.4000000059604644775390625f * hash12(param_29)));
            rgb = lerp(rgb, lerp(1.0f.xxx, _113_u_fxTint.xyz, 0.300000011920928955078125f.xxx), (((streak * fade) * _113_u_fx2.z) * 0.550000011920928955078125f).xxx);
        }
        rgb = lerp(rgb, lerp(1.0f.xxx, _113_u_fxTint.xyz, 0.25f.xxx), _113_u_fx2.y.xxx);
    }
    if (_113_u_uiOn != 0)
    {
        float4 ui = u_ui.Load(int3(spos, 0));
        float _2258;
        if (_113_u_mode == 1)
        {
            _2258 = float(_113_u_step) / 64.0f;
        }
        else
        {
            _2258 = 1.0f;
        }
        float fade_1 = _2258;
        rgb = lerp(rgb, ui.xyz, (ui.w * fade_1).xxx);
    }
    bool _2283;
    if (useHD)
    {
        _2283 = _113_u_tint != 0;
    }
    else
    {
        _2283 = useHD;
    }
    if (_2283)
    {
        rgb = lerp(rgb, float3(1.0f, 0.0f, 1.0f), 0.449999988079071044921875f.xxx);
    }
    o_color = float4(rgb, 1.0f);
}

SPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)
{
    gl_FragCoord = stage_input.gl_FragCoord;
    gl_FragCoord.w = 1.0 / gl_FragCoord.w;
    v_texCoord = stage_input.v_texCoord;
    frag_main();
    SPIRV_Cross_Output stage_output;
    stage_output.o_color = o_color;
    return stage_output;
}
