/*
===============================================================================
 BATOCERA / EMULATIONSTATION - DUAL VIDEO LAYER SHADER v38
===============================================================================

 PURPOSE
 ------------------------------------------------------------------------------
 This shader supports two operating modes from a single real VideoComponent:

 1) SINGLE-LAYER MODE
    - Standard video rendering.
    - The source video keeps its normal VideoComponent sizing behavior.
    - Border, shadows, gamma, saturation, DOT/LCD and CRT effects can be applied.

 2) DUAL-LAYER / REFLECTION MODE
    - Enabled with: <reflectionEnabled>true</reflectionEnabled>
    - The same source texture is rendered twice inside one VideoComponent:
        A. Background / reflection layer: fills the full fixed component area.
        B. Foreground / main video layer: aspect-fitted inside that area.
    - This reproduces the two-video visual structure used in the gamelist while
      keeping a single {random} VideoComponent in System View.

 IMPORTANT FOR SYSTEM VIEW RANDOM VIDEOS
 ------------------------------------------------------------------------------
 Keep the real video at top level and use:

     <path>{random}</path>

 Do not replace it with {system:random:video} if you need the native random-video
 playlist to continue to the next video automatically.

 IMPORTANT SIZING RULE
 ------------------------------------------------------------------------------
 SINGLE-LAYER MODE:
     Prefer <maxSize>W H</maxSize> when the real VideoComponent must preserve the
     source aspect ratio.

 DUAL-LAYER / REFLECTION MODE:
     Use <size>W H</size> on the real VideoComponent.
     The reflection fills 100% of this fixed area.
     The main video is aspect-fitted inside it and keeps the source aspect ratio.

 The same numerical dimensions can be used for maxSize and size. The difference
 is the behavior of the VideoComponent, not a conversion of the values.

===============================================================================
 EXAMPLE 1 - SINGLE-LAYER CRT SOFT MASK
===============================================================================

<video name="RandomVideo" extra="true">
    <path>{random}</path>
    <origin>0.5 0.5</origin>
    <pos>0.500000 0.500000</pos>
    <maxSize>0.290104 0.450000</maxSize>

    <shader>
        <path>${themePath}/art/ui/shader/blur_border_crt_dot_gamma_curve38_dual.glsl</path>

        <blur>0</blur>
        <darkenStrength>0</darkenStrength>

        <gamma>0.9</gamma>
        <shaderSaturation>1.2</shaderSaturation>

        <dotEnabled>false</dotEnabled>

        <crtEnabled>true</crtEnabled>
        <crtMaskType>0</crtMaskType>
        <crtMaskSize>2</crtMaskSize>
        <crtMaskStrength>0.40</crtMaskStrength>
    </shader>
</video>

===============================================================================
 EXAMPLE 2 - DUAL-LAYER / REFLECTION
===============================================================================

<video name="RandomVideo" extra="true">
    <path>{random}</path>
    <origin>0.5 0.5</origin>
    <pos>0.500000 0.500000</pos>
    <size>0.290104 0.450000</size>

    <shader>
        <path>${themePath}/art/ui/shader/blur_border_crt_dot_gamma_curve38_dual.glsl</path>

        <!-- Reflection layer -->
        <reflectionEnabled>true</reflectionEnabled>
        <reflectionBlur>50</reflectionBlur>
        <reflectionDarkenStrength>0.45</reflectionDarkenStrength>
        <reflectionBorderSize>0.006</reflectionBorderSize>
        <reflectionBorderColor>000000</reflectionBorderColor>
        <reflectionCornerRadius>0</reflectionCornerRadius>

        <!-- Main video placement -->
        <reflectionMainPaddingTop>0.04</reflectionMainPaddingTop>
        <reflectionMainPaddingBottom>0.04</reflectionMainPaddingBottom>
        <reflectionMainPaddingLeft>0.07</reflectionMainPaddingLeft>
        <reflectionMainPaddingRight>0.07</reflectionMainPaddingRight>

        <!-- Main video processing -->
        <blur>0</blur>
        <darkenStrength>0</darkenStrength>
        <gamma>0.9</gamma>
        <shaderSaturation>1.2</shaderSaturation>

        <dotEnabled>false</dotEnabled>

        <crtEnabled>true</crtEnabled>
        <crtMaskType>0</crtMaskType>
        <crtMaskSize>2</crtMaskSize>
        <crtMaskStrength>0.40</crtMaskStrength>
    </shader>
</video>

===============================================================================
 VALUE / UNIT CONVENTION USED BY SIZE-LIKE PARAMETERS
===============================================================================

The following parameters use the same conversion rule:

    borderSize
    cornerRadius
    innerShadowSize
    outerShadowSize
    reflectionBorderSize
    reflectionCornerRadius
    reflectionInnerShadowSize
    reflectionOuterShadowSize
    reflectionMainPaddingTop
    reflectionMainPaddingBottom
    reflectionMainPaddingLeft
    reflectionMainPaddingRight

Additional reflection aspect-ratio parameters:
    reflectionVerticalStrength
        - reduction strength on the Y axis
        - used automatically when the source video is wider than the current
          reflection <size> area
        - 0.0 = disabled
        - 0.5 = halfway between full-height and aspect-fitted height
        - 1.0 = full aspect-fitted height

    reflectionHorizontalStrength
        - reduction strength on the X axis
        - used automatically when the source video is narrower than the current
          reflection <size> area
        - 0.0 = disabled
        - 0.5 = halfway between full-width and aspect-fitted width
        - 1.0 = full aspect-fitted width

    Axis selection is fully dynamic and depends on BOTH:
        sourceAspect = texture width / texture height
        reflectionAreaAspect = current reflection area width / height in framebuffer pixels

        sourceAspect > reflectionAreaAspect -> reduce Y
        sourceAspect < reflectionAreaAspect -> reduce X
        sourceAspect == reflectionAreaAspect -> no reduction

    This means the same video can reduce X in one layout and Y in another layout,
    depending on the current <size> dimensions.

    These parameters affect only the reflection background zone.
    Main video geometry and reflectionMainPadding* remain based on the full
    component area.

Rule:
    value = 0      -> disabled / zero size
    0 < value < 1  -> proportion of the relevant reference HEIGHT
    value >= 1     -> absolute framebuffer pixels

Examples:
    <borderSize>0.01</borderSize>  -> 1% of the reference height
    <borderSize>4</borderSize>     -> 4 framebuffer pixels

Important:
    - There is NO coded maximum for these size-like parameters.
    - Negative values are not intended for theme use and are not recommended.
    - Very large values are accepted by the shader but may consume or collapse
      the visible video area.

===============================================================================
 MAIN VIDEO OPTIONS - SINGLE-LAYER OR FOREGROUND LAYER
===============================================================================

 blur
 ------------------------------------------------------------------------------
 Purpose : Gaussian-style video blur.
 XML     : <blur>25</blur>
 Coded   : minimum 0.0, NO coded maximum.
 Behavior: values <= 0 disable blur.
 Example : 0 = off, 25 = medium, 50 = strong.
 Note    : high values increase GPU cost and may become visually excessive.

 darkenStrength
 ------------------------------------------------------------------------------
 Purpose : Darkens only the sampled video/image content.
 XML     : <darkenStrength>0.45</darkenStrength>
 Coded   : clamped to 0.0 .. 1.0.
 Example : 0.0 = unchanged, 0.45 = 45% darkening, 1.0 = black.

 borderSize
 ------------------------------------------------------------------------------
 Purpose : Main video border thickness.
 XML     : <borderSize>0.008</borderSize>
 Coded   : 0 disables it; positive values have NO coded maximum.
 Units   : <1 = proportion of main-video height; >=1 = framebuffer pixels.
 Example : 0.008 = 0.8% of height, 4 = 4 pixels.

 borderColor
 ------------------------------------------------------------------------------
 Purpose : Main video border color.
 XML     : <borderColor>000000</borderColor>
 Format  : Batocera theme color, normally RRGGBB or RRGGBBAA.
 Example : 000000 = black, FFFFFFFF = opaque white, 000000AA = translucent black.

 cornerRadius
 ------------------------------------------------------------------------------
 Purpose : Main video rounded-corner radius.
 XML     : <cornerRadius>0.025</cornerRadius>
 Coded   : 0 = square corners; positive values have NO coded maximum.
 Units   : <1 = proportion of main-video height; >=1 = framebuffer pixels.
 Example : 0 = square, 0.025 = subtle rounding.

 innerShadowSize
 ------------------------------------------------------------------------------
 Purpose : Shadow drawn inward from the main video's visible edge.
 XML     : <innerShadowSize>0.01</innerShadowSize>
 Coded   : <=0 effectively disables it; NO coded maximum.
 Units   : <1 = proportion of main-video height; >=1 = framebuffer pixels.

 innerShadowColor
 ------------------------------------------------------------------------------
 Purpose : Main video inner-shadow color and alpha.
 XML     : <innerShadowColor>000000AA</innerShadowColor>
 Example : 000000 = black, 000000AA = translucent black.

 outerShadowSize
 ------------------------------------------------------------------------------
 Purpose : Shadow drawn OUTSIDE the main video surface.
 XML     : <outerShadowSize>0.020</outerShadowSize>
 Coded   : <=0 disables it; NO coded maximum.
 Units   : <1 = proportion of main-video/reference height; >=1 = framebuffer pixels.
 Note    : the vertex quad is expanded so the shadow can exist outside the video.

 outerShadowColor
 ------------------------------------------------------------------------------
 Purpose : Main video outer-shadow color and alpha.
 XML     : <outerShadowColor>000000CC</outerShadowColor>

 gamma
 ------------------------------------------------------------------------------
 Purpose : General video gamma adjustment, independent from CRT and DOT.
 XML     : <gamma>0.9</gamma>
 Coded   :
           - value <= 0.0 -> neutral fallback 1.0
           - positive values below 0.01 -> clamped to 0.01
           - NO coded maximum
 Meaning : 1.0 = neutral, <1.0 = brighter, >1.0 = darker.
 Example : 0.9 = slightly brighter, 1.10 = slightly darker.

 shaderSaturation
 ------------------------------------------------------------------------------
 Purpose : General video saturation, independent from CRT, DOT and gamma.
 XML     : <shaderSaturation>1.2</shaderSaturation>
 Coded   : minimum 0.0, NO coded maximum.
 Meaning : 0.0 = grayscale, 1.0 = original saturation, >1.0 = more saturated.
 Example : 1.2 = moderately increased saturation.

===============================================================================
 DOT / LCD PIXEL-GRID OPTIONS
===============================================================================

 dotEnabled
 ------------------------------------------------------------------------------
 Purpose : Enables the DOT/LCD square-cell grid on the main video only.
 XML     : <dotEnabled>true</dotEnabled>
 Values  : true / false.

 dotSize
 ------------------------------------------------------------------------------
 Purpose : Size of each DOT/LCD grid cell in rendered framebuffer pixels.
 XML     : <dotSize>4</dotSize>
 Coded   : clamped to 1.0 .. 64.0.
 Example : 2 = fine cells, 4 = visible grid, 8 = coarse grid.

 dotGap
 ------------------------------------------------------------------------------
 Purpose : Width of the dark separation between neighboring DOT cells.
 XML     : <dotGap>0.25</dotGap>
 Coded   : clamped to 0.0 .. 0.49.
 Meaning : 0.0 = no visible gap; 0.49 = extremely large gap.
 Example : 0.25 = clearly separated cells.

 dotStrength
 ------------------------------------------------------------------------------
 Purpose : Darkness / visibility of the DOT cell separation.
 XML     : <dotStrength>0.32</dotStrength>
 Coded   : clamped to 0.0 .. 1.0.
 Meaning : 0.0 = invisible, 1.0 = strongest / darkest separation.

===============================================================================
 CRT OPTIONS
===============================================================================

 crtEnabled
 ------------------------------------------------------------------------------
 Purpose : Enables the CRT stage on the main video only.
 XML     : <crtEnabled>true</crtEnabled>
 Values  : true / false.

 crtScanlineThickness
 ------------------------------------------------------------------------------
 Purpose : Thickness of each CRT scanline phase in ACTUAL framebuffer pixels.
 XML     : <crtScanlineThickness>2.0</crtScanlineThickness>
 Coded   : minimum effective value 1.0 pixel, NO coded maximum.
 Meaning : 1.0 = 1-pixel dark / 1-pixel bright phases,
           2.0 = 2-pixel dark / 2-pixel bright phases, etc.
 Important: the scanline size is screen-space based and therefore does NOT
            change with the source video resolution or the rendered video size.
            It also remains straight when CRT curvature is enabled.
 Example : 2.0 is a practical starting value.

 crtScanlineIntensity
 ------------------------------------------------------------------------------
 Purpose : Strength of the dark scanline phase.
 XML     : <crtScanlineIntensity>0.15</crtScanlineIntensity>
 Coded   : clamped to 0.0 .. 1.0.
 Meaning : dark phase multiplier = 1.0 - intensity.
           0.0 = no darkening, 0.15 = 85% brightness, 1.0 = black.
 Note    : the same multiplier is applied to R, G and B, so this parameter
           does not intentionally change color balance or saturation.

 crtScanlineBrightnessBoost
 ------------------------------------------------------------------------------
 Purpose : Brightness boost applied to the bright scanline phase.
 XML     : <crtScanlineBrightnessBoost>0.15</crtScanlineBrightnessBoost>
 Coded   : minimum 0.0, NO coded maximum.
 Meaning : bright phase multiplier = 1.0 + brightness boost.
 Example : 0.0 = 100% brightness, 0.15 = 115% brightness.
 Note    : the same multiplier is applied to R, G and B. Very high values can
           strongly over-brighten the image.

 crtMaskType
 ------------------------------------------------------------------------------
 Purpose : Selects the CRT phosphor/shadow-mask pattern.
 XML     : <crtMaskType>0</crtMaskType>
 Intended preset values:
           -1 = mask disabled
            0 = alternating two-cell mask / Soft Mask
            1 = RGB triad mask / RGB Mask
 Internal thresholds:
           value < -0.5 -> disabled
           -0.5 <= value < 0.5 -> alternating mask
           value >= 0.5 -> RGB triad
 Note    : there is no numeric clamp, but -1 / 0 / 1 are the intended values.

 crtMaskSize
 ------------------------------------------------------------------------------
 Purpose : Width of each CRT mask cell in actual framebuffer pixels.
 XML     : <crtMaskSize>2</crtMaskSize>
 Coded   : minimum effective value 1.0, NO coded maximum.
 Example : 1 = fine RGB mask, 2 = wider/softer mask cells.
 Note    : integer values (1, 2, 3...) generally produce the cleanest pattern.

 crtMaskStrength
 ------------------------------------------------------------------------------
 Purpose : Strength of the CRT mask channel attenuation.
 XML     : <crtMaskStrength>0.40</crtMaskStrength>
 Coded   : clamped to 0.0 .. 1.0.
 Meaning : 0.0 = mask invisible, 1.0 = strongest channel attenuation.

 crtCurvature
 ------------------------------------------------------------------------------
 Purpose : Bends the visible CRT screen edges.
 XML     : <crtCurvature>0.05</crtCurvature>
 Coded   : clamped to 0.0 .. 0.35.
 Meaning : 0.0 = flat screen, higher values = stronger curvature.
 Example : 0.03 = subtle, 0.05 = moderate, 0.10 = strong.

 crtCurvatureCorner
 ------------------------------------------------------------------------------
 Purpose : Smooths the junction between the curved horizontal and vertical CRT edges.
 XML     : <crtCurvatureCorner>0.25</crtCurvatureCorner>
 Coded   : clamped to 0.0 .. 1.0.
 Meaning : 0.0 = original CRT edge junction, 1.0 = strongest smoothing.

 videoScale
 ------------------------------------------------------------------------------
 Purpose : Global final scale for the complete rendered video block.
 XML     : <videoScale>0.90</videoScale>
 Coded   :
           - value <= 0.0 -> neutral fallback 1.0
           - positive values are clamped to 0.50 .. 1.50
 Meaning : 1.0 = nominal size, 0.90 = 90%, 1.10 = 110%.
 Notes   : Applied in the vertex stage after the internal layout is built.
           Normal mode     : scales the whole video block.
           Reflection mode : scales reflection + main video together.
           Independent from crtEnabled.

===============================================================================
 REFLECTION / BACKGROUND LAYER OPTIONS
===============================================================================

 reflectionEnabled
 ------------------------------------------------------------------------------
 Purpose : Enables dual-layer rendering.
 XML     : <reflectionEnabled>true</reflectionEnabled>
 Values  : true / false.
 false   : normal single-layer mode.
 true    : full-area reflection + aspect-fitted foreground main video.

 reflectionBlur
 ------------------------------------------------------------------------------
 Purpose : Blur applied only to the background/reflection video layer.
 XML     : <reflectionBlur>50</reflectionBlur>
 Coded   : minimum 0.0, NO coded maximum.
 Example : 0 = sharp reflection, 25 = medium, 50 = strong blur.

 reflectionDarkenStrength
 ------------------------------------------------------------------------------
 Purpose : Darkens only the background/reflection video layer.
 XML     : <reflectionDarkenStrength>0.45</reflectionDarkenStrength>
 Coded   : clamped to 0.0 .. 1.0.
 Example : 0.0 = unchanged, 0.45 = 45% darkening, 1.0 = black.

 reflectionBorderSize
 ------------------------------------------------------------------------------
 Purpose : Border thickness around the full reflection rectangle.
 XML     : <reflectionBorderSize>0.006</reflectionBorderSize>
 Coded   : 0 disables it; positive values have NO coded maximum.
 Units   : <1 = proportion of reflection height; >=1 = framebuffer pixels.
 Special : when reflectionCornerRadius <= 0, the shader uses an integer-pixel
           raster border to keep top/right/bottom/left visually symmetrical.

 reflectionBorderColor
 ------------------------------------------------------------------------------
 Purpose : Reflection-layer border color.
 XML     : <reflectionBorderColor>000000</reflectionBorderColor>

 reflectionCornerRadius
 ------------------------------------------------------------------------------
 Purpose : Rounded-corner radius of the full reflection rectangle.
 XML     : <reflectionCornerRadius>0</reflectionCornerRadius>
 Coded   : 0 = square corners; positive values have NO coded maximum.
 Units   : <1 = proportion of reflection height; >=1 = framebuffer pixels.
 Note    : 0 activates the explicitly symmetrical square-border path.

 reflectionInnerShadowSize
 ------------------------------------------------------------------------------
 Purpose : Inner shadow drawn inside the reflection rectangle.
 XML     : <reflectionInnerShadowSize>0.01</reflectionInnerShadowSize>
 Coded   : <=0 effectively disables it; NO coded maximum.
 Units   : <1 = proportion of reflection height; >=1 = framebuffer pixels.

 reflectionInnerShadowColor
 ------------------------------------------------------------------------------
 Purpose : Reflection inner-shadow color and alpha.
 XML     : <reflectionInnerShadowColor>000000AA</reflectionInnerShadowColor>

 reflectionOuterShadowSize
 ------------------------------------------------------------------------------
 Purpose : Outer shadow drawn outside the full reflection rectangle.
 XML     : <reflectionOuterShadowSize>0.020</reflectionOuterShadowSize>
 Coded   : <=0 disables it; NO coded maximum.
 Units   : <1 = proportion of reflection/component height; >=1 = framebuffer pixels.
 Note    : this value expands the real draw quad beyond the fixed <size> area.

 reflectionOuterShadowColor
 ------------------------------------------------------------------------------
 Purpose : Reflection outer-shadow color and alpha.
 XML     : <reflectionOuterShadowColor>000000CC</reflectionOuterShadowColor>

===============================================================================
 MAIN VIDEO PLACEMENT INSIDE REFLECTION AREA
===============================================================================

 reflectionMainPaddingTop / Bottom / Left / Right
 ------------------------------------------------------------------------------
 Purpose : Defines the available box for the foreground/main video inside the
           full reflection area. The source video is then aspect-fitted and centered
           inside that padded box, similar to <maxSize> behavior.

 XML examples:
     <reflectionMainPaddingTop>0.04</reflectionMainPaddingTop>
     <reflectionMainPaddingBottom>0.04</reflectionMainPaddingBottom>
     <reflectionMainPaddingLeft>0.07</reflectionMainPaddingLeft>
     <reflectionMainPaddingRight>0.07</reflectionMainPaddingRight>

 Coded   : 0 = no padding; positive values have NO coded maximum.
 Units   : <1 = proportion of the FULL REFLECTION HEIGHT, including left/right;
           >=1 = framebuffer pixels.
 Important:
     - Left and right proportional paddings are also based on reflection HEIGHT,
       not reflection width. This is intentional in the current shader.
     - Keep left + right smaller than the available width.
     - Keep top + bottom smaller than the available height.
     - If padding becomes too large, the internal box is forced to at least 1 pixel.

===============================================================================
 COLOR FORMAT
===============================================================================

Theme colors are passed by EmulationStation/Batocera to vec4 uniforms.
Typical theme syntax:

    000000      -> black
    FFFFFF      -> white
    07111FFF    -> RGB #07111F with full alpha
    000000AA    -> black with AA alpha

Use the same color syntax already accepted by the Batocera theme engine.

===============================================================================
 INTERNAL ENGINE VALUES - DO NOT ADD THESE TO THE XML
===============================================================================

 resolution
 textureSize
 outputSize
 outputOffset
 u_tex
 MVPMatrix
 VertexCoord
 TexCoord
 COLOR
 v_tex
 v_col
 v_pos
 v_geom_uv

===============================================================================
 IMPLEMENTATION NOTES
===============================================================================

 - CRT and DOT are applied to the main/foreground video, not to the reflection layer.
 - Gamma and shaderSaturation are also main-video processing controls.
 - Reflection has its own blur, darkening, border, corner and shadow controls.
 - The reflection and main video use the SAME source video texture.
 - In dual mode, the reflection fills the complete fixed VideoComponent <size>.
 - The main video preserves the source aspect ratio inside the padded inner box.
 - Outer shadows require geometry outside the nominal rectangle, so the vertex stage
   expands the draw quad while the fragment stage reconstructs nominal coordinates.
 - The square reflection border uses a quantized integer-pixel grid to avoid opposite
   sides differing by one pixel when normalized sizes produce fractional pixel sizes.

===============================================================================
*/

#if defined(VERTEX)

#if __VERSION__ >= 130
#define COMPAT_VARYING out
#define COMPAT_ATTRIBUTE in
#define COMPAT_TEXTURE texture
#else
#define COMPAT_VARYING varying
#define COMPAT_ATTRIBUTE attribute
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#define COMPAT_PRECISION mediump
#else
#define COMPAT_PRECISION
#endif

uniform mat4 MVPMatrix;
uniform vec2 outputSize;
uniform vec2 outputOffset;
uniform float outerShadowSize;
uniform float reflectionOuterShadowSize;
uniform bool reflectionEnabled;
uniform float videoScale;

COMPAT_ATTRIBUTE vec2 VertexCoord;
COMPAT_ATTRIBUTE vec2 TexCoord;
COMPAT_ATTRIBUTE vec4 COLOR;
COMPAT_VARYING vec2 v_tex;
COMPAT_VARYING vec4 v_col;
COMPAT_VARYING vec2 v_pos;
COMPAT_VARYING vec2 v_geom_uv;

void main(void)
{
    vec2 drawCoord = VertexCoord;

    // Pure geometric coordinates of the nominal VideoComponent rectangle.
    // Do NOT derive internal layout from TexCoord: video texture coordinates may
    // be altered by the VideoComponent's scaling/cropping logic.
    vec2 nominalGeomSize = max(abs(outputSize), vec2(0.000001));
    v_geom_uv = (VertexCoord - outputOffset) / nominalGeomSize;

    float effectiveOuterShadow = outerShadowSize;
    if (reflectionEnabled)
        effectiveOuterShadow = max(effectiveOuterShadow, reflectionOuterShadowSize);

    if (effectiveOuterShadow > 0.0)
    {
        float shadowPixels =
            (effectiveOuterShadow < 1.0)
            ? abs(outputSize.y) * effectiveOuterShadow
            : effectiveOuterShadow;

        vec2 nominalSize = max(abs(outputSize), vec2(1.0));
        vec2 center = outputOffset + nominalSize * 0.5;

        vec2 expandedSize = nominalSize + vec2(2.0 * shadowPixels);
        vec2 expansion = expandedSize / nominalSize;

        drawCoord = center + (VertexCoord - center) * expansion;
    }

    // Global final scale for the complete rendered video block.
    // This applies after all internal layout logic has been established,
    // so it scales the full composition as one unit:
    // - normal mode: the whole video block
    // - dual mode: reflection + main video together
    // Use the original nominal VideoComponent center as the scaling anchor.
    float finalScale = (videoScale <= 0.0) ? 1.0 : clamp(videoScale, 0.50, 1.50);
    vec2 nominalSize = max(abs(outputSize), vec2(1.0));
    vec2 scaleCenter = outputOffset + nominalSize * 0.5;
    vec2 finalDrawCoord = scaleCenter + (drawCoord - scaleCenter) * finalScale;

    gl_Position = MVPMatrix * vec4(finalDrawCoord.xy, 0.0, 1.0);
    v_tex = TexCoord;
    v_col = COLOR;
    v_pos = drawCoord;
}

#elif defined(FRAGMENT)

#if __VERSION__ >= 130
#define COMPAT_VARYING in
#define COMPAT_TEXTURE texture
out vec4 FragColor;
#else
#define COMPAT_VARYING varying
#define FragColor gl_FragColor
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#else
precision mediump float;
#endif
#define COMPAT_PRECISION mediump
#else
#define COMPAT_PRECISION
#endif

COMPAT_VARYING vec4 v_col;
COMPAT_VARYING vec2 v_tex;
COMPAT_VARYING vec2 v_pos;
COMPAT_VARYING vec2 v_geom_uv;

uniform sampler2D u_tex;
uniform COMPAT_PRECISION vec2 resolution;
uniform COMPAT_PRECISION vec2 textureSize;
uniform vec2 outputSize;
uniform vec2 outputOffset;

uniform float blur;
uniform float borderSize;
uniform vec4 borderColor;
uniform float cornerRadius;
uniform float innerShadowSize;
uniform vec4 innerShadowColor;
uniform float outerShadowSize;
uniform vec4 outerShadowColor;
uniform float darkenStrength;

uniform bool crtEnabled;
uniform float crtScanlineThickness;
uniform float crtScanlineIntensity;
uniform float crtScanlineBrightnessBoost;
uniform float crtMaskType;
uniform float crtMaskSize;
uniform float crtMaskStrength;
uniform float crtCurvature;
uniform float crtCurvatureCorner;
uniform float gamma;
uniform float shaderSaturation;

uniform bool dotEnabled;
uniform float dotSize;
uniform float dotGap;
uniform float dotStrength;

// New reflection/background layer options.
uniform bool reflectionEnabled;
uniform float reflectionBlur;
uniform float reflectionBorderSize;
uniform vec4 reflectionBorderColor;
uniform float reflectionCornerRadius;
uniform float reflectionInnerShadowSize;
uniform vec4 reflectionInnerShadowColor;
uniform float reflectionOuterShadowSize;
uniform vec4 reflectionOuterShadowColor;
uniform float reflectionDarkenStrength;

// New foreground placement options inside the big area.
uniform float reflectionMainPaddingLeft;
uniform float reflectionMainPaddingTop;
uniform float reflectionMainPaddingRight;
uniform float reflectionMainPaddingBottom;
uniform float reflectionVerticalStrength;
uniform float reflectionHorizontalStrength;

// Automatically adapt geometry-based UVs to the texture orientation used by
// the current component. VideoComponent and ImageComponent may expose the Y
// texture axis in opposite directions. The orientation is detected once in
// main() from screen-space derivatives and reused by every texture sample.
vec2 gTextureFlip = vec2(0.0);

vec4 sampleTexture(sampler2D tex, vec2 texCoord)
{
    vec2 orientedTexCoord = mix(texCoord, vec2(1.0) - texCoord, gTextureFlip);
    return COMPAT_TEXTURE(tex, orientedTexCoord);
}

vec4 sampleFilteredTexture(sampler2D tex, vec2 texCoord)
{
    return sampleTexture(tex, texCoord);
}

vec4 sampleBlurredTextureAmount(sampler2D tex, vec2 texCoord, float blurAmount)
{
    const float Pi = 6.28318530718;
    const float Directions = 16.0;
    const float Quality = 4.0;

    float blurSize = max(blurAmount, 0.0);

    if (blurSize <= 0.0)
        return sampleFilteredTexture(tex, texCoord);

    vec2 radius = blurSize / max(resolution, vec2(1.0));
    vec4 color = sampleFilteredTexture(tex, texCoord);

    for (float d = 0.0; d < Pi; d += Pi / Directions)
    {
        for (float i = 1.0 / Quality; i <= 1.0; i += 1.0 / Quality)
        {
            color += sampleFilteredTexture(
                tex,
                texCoord + vec2(cos(d), sin(d)) * radius * i
            );
        }
    }

    return color / (Quality * Directions + 1.0);
}

vec3 getCRTMask(float localMaskX)
{
    float strength = clamp(crtMaskStrength, 0.0, 1.0);

    if (crtMaskType < -0.5 || strength <= 0.0)
        return vec3(1.0);

    float cellSize = max(crtMaskSize, 1.0);
    float cell = floor(localMaskX / cellSize);
    float dimmed = 1.0 - strength;

    if (crtMaskType < 0.5)
    {
        float phase = mod(cell, 2.0);

        if (phase < 1.0)
            return vec3(1.0, dimmed, 1.0);

        return vec3(dimmed, 1.0, dimmed);
    }

    float phase = mod(cell, 3.0);

    if (phase < 1.0)
        return vec3(1.0, dimmed, dimmed);
    else if (phase < 2.0)
        return vec3(dimmed, 1.0, dimmed);

    return vec3(dimmed, dimmed, 1.0);
}

float getCRTScreenField(vec2 p, vec2 halfSize, float curve, float roundness)
{
    float ax = abs(p.x);
    float ay = abs(p.y);

    float xLimit = max(1.0 - curve * ay * ay, 0.05);
    float yLimit = max(1.0 - curve * ax * ax, 0.05);

    float dx = (ax - xLimit) * halfSize.x;
    float dy = (ay - yLimit) * halfSize.y;

    float safeHalfX = max(halfSize.x, 1.0);
    float safeHalfY = max(halfSize.y, 1.0);

    float slopeX = 2.0 * curve * ax * (safeHalfY / safeHalfX);
    float slopeY = 2.0 * curve * ay * (safeHalfX / safeHalfY);

    dy /= sqrt(1.0 + slopeX * slopeX);
    dx /= sqrt(1.0 + slopeY * slopeY);

    float r = clamp(roundness, 0.0, 1.0);

    if (r <= 0.0)
        return max(dx, dy);

    float k = 0.30 * r * min(halfSize.x, halfSize.y);
    float h = max(k - abs(dx - dy), 0.0) / max(k, 0.0001);
    return max(dx, dy) + h * h * k * 0.25;
}

vec2 getCRTScreenUV(vec2 p, float curve)
{
    float xLimit = max(1.0 - curve * p.y * p.y, 0.05);
    float yLimit = max(1.0 - curve * p.x * p.x, 0.05);

    vec2 q = vec2(p.x / xLimit, p.y / yLimit);
    return q * 0.5 + 0.5;
}

vec4 sampleCRTTextureAmount(sampler2D tex, vec2 texCoord, float maskCoordX, float blurAmount)
{
    vec2 safeTextureSize = max(textureSize, vec2(1.0));
    vec2 texelSize = 1.0 / safeTextureSize;

    vec2 curvedTexCoord = texCoord;
    vec2 pixelPosition = curvedTexCoord * safeTextureSize;
    vec2 pixelCenter = floor(pixelPosition) + vec2(0.5);
    vec2 pixelOffset = pixelPosition - pixelCenter;

    vec2 crtCoord =
        (pixelCenter + 4.0 * pixelOffset * pixelOffset * pixelOffset) * texelSize;

    vec2 halfTexel = texelSize * 0.5;
    crtCoord = clamp(crtCoord, halfTexel, vec2(1.0) - halfTexel);

    vec4 sourceColor = sampleBlurredTextureAmount(tex, crtCoord, blurAmount);
    vec3 texel = sourceColor.rgb;

    // Scanlines are defined in ACTUAL framebuffer pixels, exactly like the CRT
    // mask is defined in screen space. This keeps their physical thickness
    // constant regardless of source-video resolution, VideoComponent size or
    // CRT curvature. It also prevents the curved UV mapping from bending the
    // scanlines into a magnetic-field-like pattern.
    float scanThickness = max(crtScanlineThickness, 1.0);
    float scanIntensity = clamp(crtScanlineIntensity, 0.0, 1.0);
    float brightnessBoost = max(crtScanlineBrightnessBoost, 0.0);

    vec3 crtColor = texel;

    if (scanIntensity > 0.0)
    {
        // Neutral luminance-only scanline modulation. The same scalar factor
        // is applied to R, G and B, so scanlines do not alter color balance
        // or artificially increase saturation.
        float darkFactor = 1.0 - scanIntensity;
        float brightFactor = 1.0 + brightnessBoost;

        // One dark phase + one bright phase. crtScanlineThickness is the
        // thickness of EACH phase in framebuffer pixels.
        float scanPhase = mod(gl_FragCoord.y / scanThickness, 2.0);
        float phase = step(1.0, scanPhase);

        crtColor = texel * mix(darkFactor, brightFactor, phase);
    }

    crtColor *= getCRTMask(maskCoordX);
    return vec4(crtColor, sourceColor.a);
}

vec3 applyDotGrid(vec3 color, vec2 renderedPixelPos)
{
    float cellSize = clamp(dotSize, 1.0, 64.0);
    float gap = clamp(dotGap, 0.0, 0.49);
    float strength = clamp(dotStrength, 0.0, 1.0);

    if (strength <= 0.0 || gap <= 0.0)
        return color;

    vec2 cell = fract(renderedPixelPos / cellSize);

    float halfGap = gap * 0.5;
    float softness = min(0.04, max(halfGap * 0.5, 0.001));

    float insideX = smoothstep(halfGap, halfGap + softness, cell.x) *
        (1.0 - smoothstep(1.0 - halfGap - softness, 1.0 - halfGap, cell.x));
    float insideY = smoothstep(halfGap, halfGap + softness, cell.y) *
        (1.0 - smoothstep(1.0 - halfGap - softness, 1.0 - halfGap, cell.y));

    float insideSquare = insideX * insideY;
    float mask = mix(1.0 - strength, 1.0, insideSquare);
    return color * mask;
}

float getComputedPixelValue(float value, float defaultValue, float referenceHeightPixels)
{
    if (value == 0.0)
        return defaultValue;

    if (value < 1.0)
        return referenceHeightPixels * value;

    return value;
}

float roundToNearestPixel(float value)
{
    return floor(value + 0.5);
}

float getRoundedRectDistancePx(vec2 localPx, vec2 rectPosPx, vec2 rectSizePx, float cornerPx)
{
    vec2 halfSize = rectSizePx * 0.5;
    vec2 center = rectPosPx + halfSize;
    vec2 p = abs(localPx - center);
    vec2 q = p - halfSize + cornerPx;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - cornerPx;
}

float getRectEdgeDistancePx(vec2 localPx, vec2 rectPosPx, vec2 rectSizePx)
{
    float left = localPx.x - rectPosPx.x;
    float right = rectPosPx.x + rectSizePx.x - localPx.x;
    float top = localPx.y - rectPosPx.y;
    float bottom = rectPosPx.y + rectSizePx.y - localPx.y;
    return min(min(left, right), min(top, bottom));
}



// ------------------------------------------------------------------------
// AUTO-DETECTION FOR 3D BOX ART
// ------------------------------------------------------------------------
// 2D covers normally fill the complete rectangular texture.
// 3D scraped boxes usually contain a large transparent margin around the
// rendered object.  Sample several points around the texture perimeter and
// treat the artwork as 3D only when a significant part of that perimeter is
// transparent.  This keeps the legacy shader path completely unchanged for
// normal opaque 2D covers.
bool isLikely3DBoxArtwork(sampler2D tex)
{
    const float aThreshold = 0.05;
    float transparentCount = 0.0;

    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.03, 0.03)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.50, 0.03)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.97, 0.03)).a, aThreshold);

    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.03, 0.25)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.97, 0.25)).a, aThreshold);

    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.03, 0.50)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.97, 0.50)).a, aThreshold);

    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.03, 0.75)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.97, 0.75)).a, aThreshold);

    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.03, 0.97)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.50, 0.97)).a, aThreshold);
    transparentCount += step(COMPAT_TEXTURE(tex, vec2(0.97, 0.97)).a, aThreshold);

    // Require at least half of the sampled perimeter to be transparent.
    // This avoids classifying ordinary 2D covers with only rounded/soft
    // transparent corners as 3D artwork.
    return transparentCount >= 6.0;
}

vec4 alphaOver(vec4 top, vec4 bottom)
{
    float outA = top.a + bottom.a * (1.0 - top.a);
    vec3 outRGB = vec3(0.0);

    if (outA > 0.000001)
        outRGB = (top.rgb * top.a + bottom.rgb * bottom.a * (1.0 - top.a)) / outA;

    return vec4(outRGB, outA);
}

void main(void)
{
    // Detect whether the texture axes run in the same direction as the
    // component geometry. This keeps the existing VideoComponent behaviour
    // while correcting vertically flipped ImageComponent textures.
    float textureOrientationX =
        dFdx(v_tex.x) * dFdx(v_geom_uv.x) +
        dFdy(v_tex.x) * dFdy(v_geom_uv.x);
    float textureOrientationY =
        dFdx(v_tex.y) * dFdx(v_geom_uv.y) +
        dFdy(v_tex.y) * dFdy(v_geom_uv.y);

    gTextureFlip = vec2(
        textureOrientationX < 0.0 ? 1.0 : 0.0,
        textureOrientationY < 0.0 ? 1.0 : 0.0
    );

    vec2 elementSize = vec2(abs(outputSize.x), abs(outputSize.y));
    float localPerPixelX = max(length(vec2(dFdx(v_pos.x), dFdy(v_pos.x))), 0.000001);
    float localPerPixelY = max(length(vec2(dFdx(v_pos.y), dFdy(v_pos.y))), 0.000001);
    vec2 pixelsPerLocalUnitDrawn = vec2(1.0 / localPerPixelX, 1.0 / localPerPixelY);

    // IMPORTANT:
    // When the vertex shader expands the quad for outer shadows, v_pos is measured
    // on the expanded geometry. If we directly use that scale, the nominal video area
    // incorrectly shrinks as outerShadowSize increases, which looks like the shadow is
    // eating/cropping the video. Rebuild the original nominal local->pixel scale by
    // applying the same expansion factor used in the vertex stage.
    float effectiveOuterShadow = outerShadowSize;
    if (reflectionEnabled)
        effectiveOuterShadow = max(effectiveOuterShadow, reflectionOuterShadowSize);

    vec2 nominalSize = max(elementSize, vec2(1.0));
    vec2 expansion = vec2(1.0);

    if (effectiveOuterShadow > 0.0)
    {
        float shadowLocal =
            (effectiveOuterShadow < 1.0)
            ? abs(outputSize.y) * effectiveOuterShadow
            : effectiveOuterShadow;

        vec2 expandedSize = nominalSize + vec2(2.0 * shadowLocal);
        expansion = expandedSize / nominalSize;
    }

    vec2 pixelsPerLocalUnit = pixelsPerLocalUnitDrawn * expansion;
    vec2 elementSizePixels = elementSize * pixelsPerLocalUnit;

    // Symmetric reconstruction of the ORIGINAL nominal video coordinates.
    // v_geom_uv is geometric and independent from the video texture coordinates.
    vec2 nominalUV = vec2(0.5) + (v_geom_uv - vec2(0.5)) * expansion;
    vec2 localPixels = nominalUV * elementSizePixels;

    // ------------------------------------------------------------------------
    // ORIGINAL BEHAVIOR: unchanged when reflectionEnabled=false
    // ------------------------------------------------------------------------
    if (!reflectionEnabled)
    {
        // 3D box artwork: bypass every custom effect and reproduce the plain
        // ImageComponent texture.  The vertex shader may already have expanded
        // the quad for outerShadowSize, therefore rebuild the original texture
        // coordinates from v_tex with the same expansion factor and discard the
        // extra shadow geometry.  This preserves the source ImageComponent UV
        // orientation instead of forcing the video-oriented nominalUV mapping.
        if (isLikely3DBoxArtwork(u_tex))
        {
            vec2 plainTexCoord = vec2(0.5) + (v_tex - vec2(0.5)) * expansion;

            if (plainTexCoord.x < 0.0 || plainTexCoord.x > 1.0 ||
                plainTexCoord.y < 0.0 || plainTexCoord.y > 1.0)
            {
                discard;
            }

            FragColor = sampleTexture(u_tex, clamp(plainTexCoord, vec2(0.0), vec2(1.0))) * v_col;
            return;
        }
        vec2 middle = elementSize / 2.0;
        vec2 middlePixels = elementSizePixels / 2.0;

        float outerBorder = getComputedPixelValue(borderSize, 0.0, elementSizePixels.y);
        float innerShadow = getComputedPixelValue(innerShadowSize, 0.0, elementSizePixels.y);
        float outerShadow = getComputedPixelValue(outerShadowSize, 0.0, elementSizePixels.y);
        float cornerSize = getComputedPixelValue(cornerRadius, 0.0, elementSizePixels.y);
        float crtCurvatureCornerValue = clamp(crtCurvatureCorner, 0.0, 1.0);

        vec2 center = abs(localPixels - middlePixels);
        vec2 q = center - middlePixels + cornerSize;
        float roundedRectDistance =
            length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - cornerSize;

        float distance = roundedRectDistance;
        vec2 crtScreenP = vec2(0.0);
        float crtScreenCurve = clamp(crtCurvature, 0.0, 0.35);

        if (crtEnabled)
        {
            vec2 scaledHalfSize = max(middle, vec2(0.000001));
            vec2 scaledHalfSizePixels = scaledHalfSize * pixelsPerLocalUnit;

            // Use the reconstructed nominal geometry, not the expanded draw quad.
            // This keeps CRT curvature attached to the original video rectangle when
            // outerShadowSize expands the geometry around it.
            crtScreenP = (localPixels - middlePixels) / scaledHalfSizePixels;

            float crtDistance =
                getCRTScreenField(
                    crtScreenP,
                    scaledHalfSizePixels,
                    crtScreenCurve,
                    crtCurvatureCornerValue
                );

            distance = max(crtDistance, roundedRectDistance);
        }

        if (distance > 0.0)
        {
            if (outerShadow > 0.0 && distance <= outerShadow)
            {
                vec4 sharpOuterShadow = outerShadowColor;
                sharpOuterShadow.a = outerShadowColor.a *
                    (1.0 - clamp(distance / outerShadow, 0.0, 1.0));
                FragColor = sharpOuterShadow;
                return;
            }

            discard;
        }

        if (outerBorder > 0.0 && distance > -outerBorder)
        {
            FragColor = borderColor;
            return;
        }

        vec2 decal = vec2(
            (outerBorder / 2.0) / max(elementSizePixels.x, 1.0),
            (outerBorder / 2.0) / max(elementSizePixels.y, 1.0)
        );

        vec2 paddedTexCoord;

        if (crtEnabled)
        {
            paddedTexCoord = clamp(getCRTScreenUV(crtScreenP, crtScreenCurve), vec2(0.0), vec2(1.0));
        }
        else
        {
            // CRITICAL: the vertex shader expands the draw quad for outerShadowSize.
            // TexCoord still spans 0..1 across that expanded quad, so sampling v_tex
            // here would crop/zoom the visible video inside the nominal rectangle.
            // nominalUV instead spans 0..1 exactly across the ORIGINAL video area;
            // values outside 0..1 belong only to the external shadow region.
            paddedTexCoord = vec2(
                nominalUV.x / (1.0 - 2.0 * decal.x) - decal.x,
                nominalUV.y * (1.0 + 2.0 * decal.y) - decal.y
            );
        }

        vec4 sampledColor;
        float crtMaskCoordX = 0.0;
        if (crtEnabled)
            crtMaskCoordX = gl_FragCoord.x;

        if (crtEnabled)
            sampledColor = sampleCRTTextureAmount(u_tex, paddedTexCoord, crtMaskCoordX, blur);
        else
            sampledColor = sampleBlurredTextureAmount(u_tex, paddedTexCoord, blur);

        if (dotEnabled)
            sampledColor.rgb = applyDotGrid(sampledColor.rgb, localPixels);

        float gammaValue = (gamma <= 0.0) ? 1.0 : max(gamma, 0.01);
        if (gammaValue != 1.0)
            sampledColor.rgb = pow(max(sampledColor.rgb, vec3(0.0)), vec3(gammaValue));

        float saturationValue = max(shaderSaturation, 0.0);
        if (saturationValue != 1.0)
        {
            float luminance = dot(sampledColor.rgb, vec3(0.2126, 0.7152, 0.0722));
            sampledColor.rgb = mix(vec3(luminance), sampledColor.rgb, saturationValue);
        }

        sampledColor.rgb *= v_col.rgb;
        sampledColor.rgb = mix(sampledColor.rgb, vec3(0.0), clamp(darkenStrength, 0.0, 1.0));

        if (innerShadow > 0.0 && distance > -(outerBorder + innerShadow))
        {
            float value = abs(outerBorder + distance) / innerShadow;
            sampledColor = mix(
                sampledColor,
                innerShadowColor,
                innerShadowColor.a * (1.0 - value)
            );
        }

        FragColor = sampledColor;
        return;
    }

    // ------------------------------------------------------------------------
    // DUAL-LAYER MODE
    // ------------------------------------------------------------------------

    // IMPORTANT FOR DUAL MODE:
    // The outer-shadow expansion must NOT change the virtual pixel dimensions of
    // the reflection/main-video layout. v_pos already describes the expanded quad,
    // so pixelsPerLocalUnitDrawn is the correct physical framebuffer scale here.
    // Using the expansion-corrected scale from the legacy single-layer path makes
    // the whole dual layout grow when reflectionOuterShadowSize is enabled, which
    // appears as a large extra rectangular block.
    vec2 dualElementSizePixels = elementSize * pixelsPerLocalUnitDrawn;
    vec2 dualLocalPixels = nominalUV * dualElementSizePixels;

    // BACKGROUND / REFLECTION LAYER
    // Default behavior: use the full component area.
    // Special behavior for widescreen videos: keep the full component width,
    // but reduce the reflection height to the natural video height implied by
    // that width. This removes the excessive empty top/bottom reflection area
    // visible with 16:9 / modern content, while preserving the original design
    // for 4:3 and TATE / vertical videos.
    vec2 safeTextureSize = max(textureSize, vec2(1.0));
    float sourceAspect = safeTextureSize.x / safeTextureSize.y;
    float verticalStrength = clamp(reflectionVerticalStrength, 0.0, 1.0);
    float horizontalStrength = clamp(reflectionHorizontalStrength, 0.0, 1.0);

    vec2 reflectionPosPx = vec2(0.0);
    vec2 reflectionSizePx = max(dualElementSizePixels, vec2(1.0));
    float fullWidthPx = reflectionSizePx.x;
    float fullHeightPx = reflectionSizePx.y;
    float reflectionAreaAspect = fullWidthPx / fullHeightPx;

    // Dynamic axis selection:
    // - If the source video is wider than the current reflection area, the extra
    //   space is vertical, so reduce the reflection on the Y axis.
    // - If the source video is narrower than the current reflection area, the extra
    //   space is horizontal, so reduce the reflection on the X axis.
    // The comparison is made in framebuffer pixels, so it automatically adapts to
    // every XML <size> used by the theme.
    const float aspectEpsilon = 0.001;

    if (verticalStrength > 0.0 && sourceAspect > (reflectionAreaAspect + aspectEpsilon))
    {
        float fittedHeightPx = fullWidthPx / sourceAspect;
        fittedHeightPx = min(fittedHeightPx, fullHeightPx);

        float blendedHeightPx = mix(fullHeightPx, fittedHeightPx, verticalStrength);
        blendedHeightPx = clamp(blendedHeightPx, 1.0, fullHeightPx);

        float verticalInsetPx = max((fullHeightPx - blendedHeightPx) * 0.5, 0.0);
        reflectionPosPx.y += verticalInsetPx;
        reflectionSizePx.y = blendedHeightPx;
    }
    else if (horizontalStrength > 0.0 && sourceAspect < (reflectionAreaAspect - aspectEpsilon))
    {
        float fittedWidthPx = fullHeightPx * sourceAspect;
        fittedWidthPx = min(fittedWidthPx, fullWidthPx);

        float blendedWidthPx = mix(fullWidthPx, fittedWidthPx, horizontalStrength);
        blendedWidthPx = clamp(blendedWidthPx, 1.0, fullWidthPx);

        float horizontalInsetPx = max((fullWidthPx - blendedWidthPx) * 0.5, 0.0);
        reflectionPosPx.x += horizontalInsetPx;
        reflectionSizePx.x = blendedWidthPx;
    }

    float reflectionBorderPx = getComputedPixelValue(reflectionBorderSize, 0.0, reflectionSizePx.y);
    float reflectionInnerShadowPx = getComputedPixelValue(reflectionInnerShadowSize, 0.0, reflectionSizePx.y);
    float reflectionOuterShadowPx = getComputedPixelValue(reflectionOuterShadowSize, 0.0, reflectionSizePx.y);
    float reflectionCornerPx = getComputedPixelValue(reflectionCornerRadius, 0.0, reflectionSizePx.y);

    bool backgroundVisible = false;
    vec4 backgroundColor = vec4(0.0);

    // Rounded reflection mask.
    // IMPORTANT: reflectionCornerRadius must clip the reflection layer itself.
    // The previous implementation only used reflectionDistance for border/shadow
    // calculations, so the reflected video was still sampled in the four cut corners.
    float reflectionDistance = getRoundedRectDistancePx(
        dualLocalPixels,
        reflectionPosPx,
        reflectionSizePx,
        reflectionCornerPx
    );

    // Outside the rounded reflection shape: only the optional outer shadow may remain.
    if (reflectionDistance > 0.0)
    {
        if (reflectionOuterShadowPx > 0.0 && reflectionDistance <= reflectionOuterShadowPx)
        {
            backgroundVisible = true;
            backgroundColor = reflectionOuterShadowColor;
            backgroundColor.a = reflectionOuterShadowColor.a *
                (1.0 - clamp(reflectionDistance / reflectionOuterShadowPx, 0.0, 1.0));
        }
    }
    else
    {
        // We are inside the actual rounded reflection shape.
        vec2 reflectionLocalPx = dualLocalPixels - reflectionPosPx;
        vec2 reflectionUV = clamp(reflectionLocalPx / reflectionSizePx, vec2(0.0), vec2(1.0));

        bool useExplicitReflectionBorder = (reflectionCornerPx <= 0.0);

        // Integer raster grid used only for the square reflection border.
        vec2 reflectionRasterSize = max(vec2(1.0), vec2(
            roundToNearestPixel(reflectionSizePx.x),
            roundToNearestPixel(reflectionSizePx.y)
        ));

        float reflectionBorderRaster = 0.0;
        if (reflectionBorderPx > 0.0)
            reflectionBorderRaster = max(1.0, roundToNearestPixel(reflectionBorderPx));

        vec2 reflectionRasterCoord = clamp(
            reflectionUV * reflectionRasterSize,
            vec2(0.0),
            reflectionRasterSize - vec2(0.0001)
        );

        vec2 reflectionPixelIndex = floor(reflectionRasterCoord);
        bool reflectionBorderHit = (
            reflectionPixelIndex.x < reflectionBorderRaster ||
            reflectionPixelIndex.y < reflectionBorderRaster ||
            reflectionPixelIndex.x >= (reflectionRasterSize.x - reflectionBorderRaster) ||
            reflectionPixelIndex.y >= (reflectionRasterSize.y - reflectionBorderRaster)
        );

        if (reflectionBorderPx > 0.0 &&
            ((useExplicitReflectionBorder && reflectionBorderHit) ||
             (!useExplicitReflectionBorder && reflectionDistance > -reflectionBorderPx)))
        {
            backgroundVisible = true;
            backgroundColor = reflectionBorderColor;
        }
        else
        {
            vec4 reflectionSample = sampleBlurredTextureAmount(u_tex, reflectionUV, reflectionBlur);
            reflectionSample.rgb *= v_col.rgb;
            reflectionSample.rgb = mix(
                reflectionSample.rgb,
                vec3(0.0),
                clamp(reflectionDarkenStrength, 0.0, 1.0)
            );

            if (reflectionInnerShadowPx > 0.0 &&
                reflectionDistance > -(reflectionBorderPx + reflectionInnerShadowPx))
            {
                float value = abs(reflectionBorderPx + reflectionDistance) / reflectionInnerShadowPx;
                reflectionSample = mix(
                    reflectionSample,
                    reflectionInnerShadowColor,
                    reflectionInnerShadowColor.a * (1.0 - value)
                );
            }

            backgroundVisible = true;
            backgroundColor = reflectionSample;
        }
    }

    // FOREGROUND / MAIN VIDEO LAYER
    // IMPORTANT: widescreen reflection fitting only changes the BACKGROUND layer.
    // The main video keeps the original validated dual-mode geometry based on the
    // full component area, so reflectionMainPadding* behaves exactly as before.
    float padLPx = getComputedPixelValue(reflectionMainPaddingLeft, 0.0, dualElementSizePixels.y);
    float padTPx = getComputedPixelValue(reflectionMainPaddingTop, 0.0, dualElementSizePixels.y);
    float padRPx = getComputedPixelValue(reflectionMainPaddingRight, 0.0, dualElementSizePixels.y);
    float padBPx = getComputedPixelValue(reflectionMainPaddingBottom, 0.0, dualElementSizePixels.y);

    // Available foreground box after padding.
    // In the gamelist this corresponds to the area in which the second video uses <maxSize>1 1</maxSize>.
    vec2 mainBoxPosPx = vec2(padLPx, padTPx);
    vec2 mainBoxSizePx = vec2(
        max(dualElementSizePixels.x - padLPx - padRPx, 1.0),
        max(dualElementSizePixels.y - padTPx - padBPx, 1.0)
    );

    // Preserve the source video aspect ratio inside the foreground box,
    // exactly like a VideoComponent using maxSize.
    float boxAspect = mainBoxSizePx.x / mainBoxSizePx.y;

    vec2 mainSizePx = mainBoxSizePx;

    if (sourceAspect > boxAspect)
        mainSizePx.y = mainBoxSizePx.x / sourceAspect;
    else
        mainSizePx.x = mainBoxSizePx.y * sourceAspect;

    // Center the fitted foreground video inside its padded box.
    vec2 mainPosPx = mainBoxPosPx + (mainBoxSizePx - mainSizePx) * 0.5;

    float mainBorderPx = getComputedPixelValue(borderSize, 0.0, mainSizePx.y);
    float mainInnerShadowPx = getComputedPixelValue(innerShadowSize, 0.0, mainSizePx.y);
    float mainOuterShadowPx = getComputedPixelValue(outerShadowSize, 0.0, mainSizePx.y);

    // Keep cornerRadius visually consistent across source aspect ratios.
    // Previously it used mainSizePx.y, so a widescreen source fitted into the
    // same box received a much smaller radius than a square source.
    // Using the longest fitted side preserves the square result while
    // compensating 16:9 / 4:3 videos without changing the hard v51 mask.
    float mainCornerReferencePx = max(mainSizePx.x, mainSizePx.y);
    float mainCornerPx = getComputedPixelValue(cornerRadius, 0.0, mainCornerReferencePx);

    vec2 mainLocalPx = dualLocalPixels - mainPosPx;
    float mainRoundedDistance = getRoundedRectDistancePx(dualLocalPixels, mainPosPx, mainSizePx, mainCornerPx);
    float mainDistance = mainRoundedDistance;

    vec2 mainHalfPx = mainSizePx * 0.5;
    vec2 mainCenterPx = mainPosPx + mainHalfPx;
    vec2 crtScreenP = vec2(0.0);
    float crtScreenCurve = clamp(crtCurvature, 0.0, 0.35);
    float crtCurvatureCornerValue = clamp(crtCurvatureCorner, 0.0, 1.0);

    if (crtEnabled)
    {
        vec2 scaledHalfPx = max(mainHalfPx, vec2(0.000001));
        crtScreenP = (dualLocalPixels - mainCenterPx) / scaledHalfPx;

        float crtDistance = getCRTScreenField(
            crtScreenP,
            scaledHalfPx,
            crtScreenCurve,
            crtCurvatureCornerValue
        );

        mainDistance = max(crtDistance, mainRoundedDistance);
    }

    // Rounded-corner softening for the foreground video only.
    // IMPORTANT:
    // - The original v51 hard visibility cut is preserved.
    // - No alpha coverage is generated.
    // - No reflection/background color is mixed into the video edge.
    // - Only the last ~1 framebuffer pixel INSIDE the four rounded arcs is
    //   slightly darkened to visually soften stair-stepping without white halos.
    vec2 mainAbsFromCenterPx = abs(dualLocalPixels - mainCenterPx);
    vec2 mainCornerStartPx = max(mainHalfPx - vec2(mainCornerPx), vec2(0.0));
    bool mainRoundedCornerZone = (
        mainCornerPx > 0.0 &&
        mainAbsFromCenterPx.x > mainCornerStartPx.x &&
        mainAbsFromCenterPx.y > mainCornerStartPx.y
    );

    bool mainVisible = false;
    vec4 mainColor = vec4(0.0);

    if (mainDistance > 0.0)
    {
        if (mainOuterShadowPx > 0.0 && mainDistance <= mainOuterShadowPx)
        {
            mainVisible = true;
            mainColor = outerShadowColor;
            mainColor.a = outerShadowColor.a *
                (1.0 - clamp(mainDistance / mainOuterShadowPx, 0.0, 1.0));
        }
    }
    else if (mainBorderPx > 0.0 && mainDistance > -mainBorderPx)
    {
        mainVisible = true;
        mainColor = borderColor;
    }
    else
    {
        vec2 mainUV;
        if (crtEnabled)
            mainUV = clamp(getCRTScreenUV(crtScreenP, crtScreenCurve), vec2(0.0), vec2(1.0));
        else
            mainUV = clamp(mainLocalPx / mainSizePx, vec2(0.0), vec2(1.0));

        float crtMaskCoordX = crtEnabled ? gl_FragCoord.x : 0.0;
        vec4 mainSample;

        if (crtEnabled)
            mainSample = sampleCRTTextureAmount(u_tex, mainUV, crtMaskCoordX, blur);
        else
            mainSample = sampleBlurredTextureAmount(u_tex, mainUV, blur);

        if (dotEnabled)
            mainSample.rgb = applyDotGrid(mainSample.rgb, mainLocalPx);

        float gammaValue = (gamma <= 0.0) ? 1.0 : max(gamma, 0.01);
        if (gammaValue != 1.0)
            mainSample.rgb = pow(max(mainSample.rgb, vec3(0.0)), vec3(gammaValue));

        float saturationValue = max(shaderSaturation, 0.0);
        if (saturationValue != 1.0)
        {
            float luminance = dot(mainSample.rgb, vec3(0.2126, 0.7152, 0.0722));
            mainSample.rgb = mix(vec3(luminance), mainSample.rgb, saturationValue);
        }

        mainSample.rgb *= v_col.rgb;
        mainSample.rgb = mix(mainSample.rgb, vec3(0.0), clamp(darkenStrength, 0.0, 1.0));

        // Internal-only rounded-corner anti-aliasing.
        // Keep alpha fully opaque and never mix with the reflection layer.
        // The hard v51 mask still decides whether a pixel belongs to the video.
        if (mainRoundedCornerZone && mainRoundedDistance <= 0.0)
        {
            float cornerAAWidthPx = 1.0;
            float cornerInteriorCoverage = smoothstep(
                0.0,
                cornerAAWidthPx,
                -mainRoundedDistance
            );

            // At the exact arc edge the pixel is slightly darker, then returns
            // smoothly to the untouched video color one pixel inward.
            float cornerEdgeShade = mix(0.75, 1.0, cornerInteriorCoverage);
            mainSample.rgb *= cornerEdgeShade;
        }

        if (mainInnerShadowPx > 0.0 && mainDistance > -(mainBorderPx + mainInnerShadowPx))
        {
            float value = abs(mainBorderPx + mainDistance) / mainInnerShadowPx;
            mainSample = mix(
                mainSample,
                innerShadowColor,
                innerShadowColor.a * (1.0 - value)
            );
        }

        mainVisible = true;
        mainColor = mainSample;
    }

    if (!backgroundVisible && !mainVisible)
        discard;

    if (!backgroundVisible)
    {
        FragColor = mainColor;
        return;
    }

    if (!mainVisible)
    {
        FragColor = backgroundColor;
        return;
    }

    FragColor = alphaOver(mainColor, backgroundColor);
}
#endif
