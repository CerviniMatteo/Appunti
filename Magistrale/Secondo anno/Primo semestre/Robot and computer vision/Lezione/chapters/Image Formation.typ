#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.5.2" : canvas, draw
= Image Formation

An imaging device works by collecting light reflected from objects in the scene and  creating a two-dimensional image. 

If we want to use the image to gain information about the scene, we need to be familiar with the nature of this process that we would like to be able to reverse.

#note("The word “camera” is the Latin word for “chamber”. It was originally used in reference to the camera obscura (dark chamber), a dark, enclosed room used by artists and scientists in the sixteenth century to observe the projected image of an external object through a small hole. Over time, the term was adapted to refer to the devices used to capture and record images, such as cameras")

== Perspective Projection

The simplest geometric model of image formation is the pinhole camera, represented in the figure below:

#figure(
image("../images/1/pinhole_camera.png", width: 60%),
caption: [Schema of a pinhole camera.]
)

#note("It is based on the principle of the camera obscura. A tiny hole in one wall of a dark room allows light rays to enter and form an image of the outside world on the opposite wall, called the image plane.")

Every point in the scene emits or reflects light. The amount of light

depends on the properties of the material and on the illumination of the scene.

#definition[Pinhole Camera Model][

Let $M$ be a point in the scene with coordinates $(X, Y, Z)$, and let

$M'$ be its projection onto the image plane through the pinhole $C$,

with coordinates $(X', Y', Z')$. If $f$ is the distance between $C$

and the image plane (focal length), from the similarity of the

triangles we obtain:

$ (-X') / f = X / Z quad (-Y') / f = Y / Z $

Therefore:

$ X' =-f X / Z quad Y' = -f Y / Z quad Z' = -f $

]

The image plane is placed at a fixed distance $f$ from the camera center $C$. Therefore, its depth coordinate is constant:

$ Z' = -f $

The scene point $M$, instead, has depth coordinate $Z$. Thus, $f$ is not equal to $Z$: $Z$ is the depth of the scene point with respect to the camera, while $f$ is the fixed distance between the camera center and the image plane.

This is why the similar triangles give:

$ (-X') / f = X / Z quad (-Y') / f = Y / Z $

where:

$ f = -Z' $

Note that the image is inverted with respect to the scene, both left-right and top-bottom, as indicated by the minus sign.

These equations define the image formation process, which is called perspective projection.

The parameter *f* determines the scale of the projected image: if the image plane is closer to the pinhole, the image is reduced in size, while it becomes larger as $f$ increases. Since the physical size of the image plane is fixed, 
moving the image plane farther from the pinhole also reduces the field of view, 
that is, the solid angle containing the portion of the scene that appears in the image.

The division by $Z$ produces the *foreshortening effect*: objects appear smaller as their distance from the camera increases.
Thus, equal-sized objects have progressively smaller projections in the image.

*Foreshortening* is the apparent shortening of an object's length.
It occurs when the object has a component oriented along the viewing direction.
Objects extending in depth therefore appear compressed in the image.
This effect is caused by perspective scaling and depends on distance.

For example, the sleepers of a railway track have approximately the same length in reality, but the ones farther from the camera appear progressively shorter in the image.

#figure(
image("../images/1/railway.png", width: 79%),
caption: [Foreshortening effect in a railway track.]
)

#note("In the words of Leonardo da Vinci: “Infra le cose d’egual grandezza quella che sarà più distante dall’ochio si dimostrerà di minore figura”")

If the object being framed is relatively thin compared to its average distance from

the observer, one can approximate the perspective projection with the orthographic

projection. The idea is as follows: if the depth $Z$ of the object points varies
 over an interval $Z_0 plus.minus Delta Z$, with:

$ abs(Delta Z) / Z_0 << 1 $

then the perspective scale factor $f/Z$ can be approximated by the constant

$ f/Z_0 $.

The projection equations then become:

$ X' = -f / Z_0 X, quad Y' = -f / Z_0 Y, $

which is an orthographic projection composed with a scaling by a factor of $f/Z_0$.

Leonardo da Vinci recommended using this approximation whenever

$ abs(Delta Z) / Z_0 < 1 / 10 $

=== Weak Perspective Projection

In a weak perspective projection, the depth $Z$ is assumed to vary only slightly within the scene. Therefore, the division by $Z$ can be approximated by a constant average depth $Z_0$.

The coordinates of the projected point are then given by

$ cases(

x_c = -f X / Z_0,

y_c = -f Y / Z_0

) $

#figure(

image("../images/1/weak_perspective.png", width: 60%),

caption: [Weak perspective projection diagram.]

)

Under this approximation, all points in the scene are assumed to have approximately the same depth. Consequently, the perspective scaling factor $-f/Z$ can be considered approximately constant.

Weak perspective therefore preserves the overall perspective scale associated with the distance of the object from the camera, while neglecting the small depth variations within the object. It can therefore be interpreted as an orthographic projection followed by a uniform scaling by the factor $f/Z_0$.

It is a useful approximation when the depth variation is small compared with the average distance of the scene from the camera.

=== Orthographic Projection

In an orthographic projection, perspective effects are completely neglected. In particular, the depth-dependent scaling factor is not present, so the projected coordinates do not depend on $Z$.

With the coordinate convention used here, the projected coordinates are

$ cases(

x_c = X,

y_c = Y

) $

#figure(

image("../images/1/orthographic_projection.png", width: 60%),

caption: [Orthographic projection diagram.]

)

Therefore, points at different depths are projected onto the image plane with the same scale. Parallel lines in the scene remain parallel in the projection, and the apparent size of an object does not change with its distance from the camera.

Orthographic projection can therefore be seen as a further simplification of weak perspective: while weak perspective retains a constant scale factor $f/Z_0$, orthographic projection removes this scale factor altogether.

Although weak-perspective projection is an acceptable model for many imaging conditions, as
suming pure orthographic projection is usually unrealistic.


== Lenses

In a real camera, the pinhole of the ideal *pinhole camera* is replaced by a *lens*. A lens allows a much larger amount of light to reach the image sensor while still forming a focused image. This enables shorter exposure times and generally improves image quality.

The *optical axis* is the line passing through the optical centre $O$ of the lens and perpendicular to the image plane. It represents the main axis of the optical system.

#definition[Refraction][

The operation of a lens is based on *refraction*: refraction is the change in direction of light as it passes from one medium to another with a different refractive index. This change in direction is governed by Snell's law, which relates the angles of incidence and refraction to the refractive indices of the two media.

]

According to Snell's law:

#definition[Snell's Law][

Snell's law describes how light changes direction when it passes from one medium to another with a different refractive index. It states that

$ n_1 sin(theta_1) = n_2 sin(theta_2) $

where $n_1$ and $n_2$ are the refractive indices of the two media, while $theta_1$ and $theta_2$ are the angles of incidence and refraction.

]

Since the lens material has a different refractive index from air, light is refracted at the lens surfaces. The *curvature of the surfaces* determines how strongly the rays are deviated, allowing rays coming from the same scene point to converge onto the same point of the image plane.

#figure(
image("../images/1/snell.png", width: 30%),
caption: [Optical refraction according to Snell's law.]
)

=== Thins lenses

Let us now consider a lens with two spherical surfaces of radius $R$ and index of refraction $n$. We assume that the lens is surrounded by vacuum, or to an excellent approximation by air, with an index of refraction equal to $1$. We also assume that the lens is *thin*, meaning that a ray entering the lens and being refracted at one surface is effectively refracted again at the other surface without any significant propagation distance inside the lens.

For an ideal *thin lens*, two properties are particularly useful:

1. Rays parallel to the optical axis are refracted so that they pass through the corresponding *focal point*.

2. A ray passing through the optical centre $O$ is approximately undeviated.

Consider a point $P$ located at negative depth $z$ with respect to the optical centre and denote by $(P O)$ the ray passing through $P$ and the centre $O$ of the lens.

#figure(
image("../images/1/thin_lense.png", width: 60%),
caption: [Schema of a thin lens.]
)

As follows from Snell's law and the geometric relations of the thin-lens model, the ray $(P O)$ passing through the point $P$ and the optical centre $O$ is not deviated by the lens. The other rays leaving $P$ are refracted by the lens and converge at a single point $P'$ on the opposite side of the lens. Therefore, $P$ and $P'$ are *conjugate points*, and $P'$ lies on the same line $(P O)$ at depth $z'$.

#definition[Focal points][The *focal points* $F$ and $F'$ are the two points on the optical axis where rays parallel to the optical axis are focused: $F$ lies on the object side of the lens, while $F'$ lies on the image side.]
#definition[Focal length][The *focal length* $f$ is the distance between the optical centre $O$ and either focal point:

$ O F = O F' = f $
]

Thus, $F$ and $F'$ denote points, whereas $f$ denotes the corresponding focal length.


The *focal length* $f$ depends on the curvature of the lens surfaces and on the refractive index of the lens material.

For a simplified symmetric thin lens, the focal length can be approximated by

$ f = R / (2(n - 1)) $

where $R$ is the radius of curvature of the lens surfaces and $n$ is the refractive index of the lens material.

On the image below, the focal length $f$ is labeled as D, to be sure to make no confusion with the focal length of the camera:
#figure(
image("../images/1/optical_axis.png", width: 60%),
caption: [Schema of the optical axis, optical centre, and focal points.]
)

The focal length determines the *scale of the projection* and contributes to determining the *field of view*: a longer focal length produces a larger image and a narrower field of view, while a shorter focal length produces a smaller image and a wider field of view. However, the field of view is not determined by the focal length alone; it also depends on the effective area of the image sensor.

The positions of a scene point $P$ and its image $P'$ are related by the *thin lens equation*.

#definition[Equation of the thin lens][

Given a point $P$ of the scene, its image (or conjugate point) $P'$ can be constructed using two special rays departing from $P$: the ray parallel to the optical axis, which after refraction passes through the focal point $F'$, and the ray that passes through the optical centre $O$ without being deviated.

Using this construction and the similarity of the resulting triangles, we obtain the *thin lens equation*:

$ 1/Z + 1/Z' = 1/f $

where $Z=z$ is the positive distance of the scene point from the lens, $Z'=z'$ is the positive distance of its image from the lens, and $f$ is the focal length.
]

The image of a point in the scene at distance $Z$ from the lens is produced, when in focus, at a distance $Z'$ from the lens. Thus, unlike the ideal pinhole model, the position of the image plane required for sharp focus depends on the depth of the scene point.

The image of the point $P$, when in focus, is formed at the same image position predicted by the pinhole model, with the pinhole located at the optical centre $O$ of the lens. In fact, the ray passing through $O$ is common to the two geometric constructions. The other light rays collected by the lens increase the amount of light reaching $P'$ while being refracted so that they converge at the same image point.

#figure(
image("../images/1/conjugate_point.png", width: 60%),
caption: [Schema of the conjugate point construction using the thin lens model.]
)

The relation between the thin-lens model and the pinhole model becomes particularly clear for objects located very far from the lens.

Letting $Z arrow infinity$ in the thin lens equation gives $Z' arrow f$. Thus, $f$ is the distance between the optical centre $O$ and the plane where objects such as stars, which are effectively located at infinity, are focused.

Unlike the ideal pinhole model, a real lens has a *finite aperture*, allowing many rays from the same scene point to reach the sensor. The diameter of this aperture determines the amount of light collected by the lens.

#note[
If the image plane is not located at the position prescribed by the thin lens equation, the rays do not converge exactly on the image plane. Instead, the image of a point is spread over a blurred disk called the *circle of confusion*.]

The photosensitive elements of the sensor have a small but finite size. As long as the circle of confusion remains sufficiently small with respect to the size of a photosensitive element, the image is considered to be acceptably in focus. Therefore, there is an interval of scene depths for which points are acceptably in focus.

This range of depths is called the *depth of field*. It increases as the aperture diameter decreases, or equivalently as the *f-number* increases. The f-number is defined as the ratio between the focal length and the aperture diameter:

$ N = f / D $

where $D$ is the diameter of the aperture. In the limiting case of a pinhole camera, the depth of field is theoretically infinite. On the other hand, increasing the aperture diameter increases the amount of light collected by the lens.

Real lenses are not perfect and can introduce *optical aberrations*, causing rays to deviate from their ideal paths and reducing image sharpness. Lens design aims to minimize these effects.

#note[

For a non-thin lens, there is no single physical point that can be considered its optical center. Instead, two *nodal points*, a front and a rear one, characterize its optical behaviour. A ray directed toward the front nodal point emerges from the rear nodal point with the same angle relative to the optical axis. For a thin lens, the two nodal points approximately coincide with the optical centre $O$.

]

=== Thick Lenses

A more realistic model of a simple optical system is the *thick lens*. Unlike a thin lens, a thick lens cannot be represented by a single optical centre. Instead, its geometry is characterized by two *principal points* $H$ and $H'$, associated with the object and image sides of the lens. The equations describing a thick lens have the same form as the pinhole perspective and thin-lens equations, but with an offset introduced by the principal points. In particular, the distances $-z$ and $z'$ are measured from the planes perpendicular to the optical axis passing through $H$ and $H'$, respectively. 

In this model, the only ray that is not deviated is the ray travelling along the optical axis.

The behaviour of a lens can be described using the *paraxial refraction equation*, which is valid when the angle $alpha$ between a ray and the optical axis is small and the approximation $sin(alpha) approx alpha$ holds. 

For refraction at a spherical interface, the paraxial equation is

$ n_1 / d_1 + n_2 / d_2 = (n_2 - n_1) / R $

where $n_1$ and $n_2$ are the refractive indices of the two media, $d_1$ and $d_2$ are the distances of the object and image from the interface, and $R$ is the radius of curvature of the interface.

For rays farther from the optical axis, the paraxial approximation is no longer sufficiently accurate. The higher-order terms depend on the distance $h$ between the optical axis and the point where the ray intersects the interface. Consequently, rays striking the lens farther from the optical axis are generally focused at positions different from those predicted by the paraxial model.

=== Abberrations

This effect produces *spherical aberration*.

Consider a point $P$ on the optical axis and its ideal paraxial image $P'$. Rays passing through $P$ at different distances from the optical axis are focused at different positions along the optical axis. The displacement between the paraxial image $P'$ and the intersection of a non-paraxial ray with the optical axis is called *longitudinal spherical aberration*. If the rays are observed on a fixed image plane, their displacement from the optical axis is called *transverse spherical aberration*.

Consequently, rays originating from a single object point do not converge to a single point but form a *circle of confusion* on the image plane. The circle with the smallest diameter is called the *circle of least confusion* and does not, in general, coincide with the paraxial image point.

Other primary monochromatic aberrations are *coma*, *astigmatism*, *field curvature*, and *distortion*. These aberrations generally reduce image quality by blurring object points. Distortion differs from the others because it changes the overall geometric shape of the image rather than simply reducing its sharpness.


Lenses can also suffer from *chromatic aberration*. Since the refractive index of a material depends on wavelength, the focal length also varies with wavelength. Consequently, different wavelengths can be focused at different positions. This produces *longitudinal chromatic aberration* along the optical axis and *transverse chromatic aberration* in the image plane.

#figure(
image("../images/1/abberrations.png", width: 50%)
)


Optical aberrations can be reduced by combining several simple lenses with carefully chosen shapes and refractive indices, forming *compound lenses*. These systems can still be described using the thick-lens model. However, the different lens elements and apertures can partially block light rays coming from scene points away from the optical axis. This phenomenon is called *vignetting*.

=== Vignetting

The *vignetting effect* is a phenomenon in which the brightness of an image decreases progressively from the center toward the edges and corners. For points of the scene located far from the optical axis, the corresponding light rays reach the lens at larger angles and can be partially blocked by the *lens barrel*, the aperture, or other optical elements inside the lens.

#figure(
image("../images/1/vigneting.png", width: 53%),
caption: [Vignetting diagram.]
)
As a result, less light reaches the corresponding regions of the sensor, producing a gradual *darkening effect* toward the image periphery. Vignetting is therefore particularly noticeable in the corners of the image, where the reduction in the amount of collected light is generally greatest.

Vignetting can be caused by the physical design of the camera, including the lens aperture, the arrangement of optical elements, and mechanical structures that partially obstruct off-axis light rays. The effect can be corrected during image processing by applying a *spatially varying gain* that compensates for the reduced illumination.


#figure(
image("../images/1/vigneting2.png", width: 30%),
caption: [Vignetting effect.]
)


== Telecentric optics

It is interesting to note that by placing a diaphragm with a hole in correspondence of
the focus F

#figure(
image("../images/1/telecentric_camera.png", width: 50%),
caption: [Telecentric camera setup]
)

rays leaving M in a direction parallel to the optical axis are selected, while other rays are blocked. 

This results in a device that produces an image according to a pattern that is obviously different from the pinhole/perspective model.

The image of the point M, in fact, does not depend on its depth: this is indeed a telecentric camera, which realises an orthographic projection.


== Radiometry 

Light is emitted by the Sun or by other light sources and interacts with the objects in the scene. Part of the light is absorbed by the objects, while another part is scattered and propagates in different directions. Some of these directions point towards the camera sensor and contribute to the formation of the image.

#figure(
image("../images/1/reflectance.png", width: 60%),
caption: [Scattering of light by a surface.]
)


The brightness $I(M')$ of a pixel $M'$ in the image is proportional to the amount of light scattered by the surface $S_M$ towards the camera, where $S_M$ is the portion of the surface centred at the scene point $M$ that projects onto the pixel $M'$. The amount of scattered light depends mainly on the *surface reflectance* and on the spatial distribution of the light sources.

#note("A material is characterised, from a radiometric point of view, by its *reflectance*, defined as the ratio between the energy reflected by a surface and the total energy incident on it. Reflectance depends on the physical properties of the material, the *wavelength* of the light, and the *incident and viewing directions*.")

The amount of light travelling along a ray is formally described by the *radiance* $L(M,v)$. Radiance is defined as the power of light radiation per unit area and per unit solid angle emitted or received at point $M$ along direction $v$.

Neglecting attenuation caused by the atmosphere, the radiance $L_o$ leaving a surface point $M$ towards the camera is equal to the radiance reaching the image point $M'$ from the same direction:

$ I(M') = L_o(M,v) $

=== BRDF

The way a material reflects light is described by the *Bidirectional Reflectance Distribution Function (BRDF)*, denoted by $rho(M,v,s)$. 

It depends on:

- the surface point $M$;
- the *viewing direction* $v$;
- the *lighting direction* $s$.

In general, the BRDF is a 4D function, since it is parameterised by the angular coordinates of the viewing and lighting directions. For many materials, however, it depends only on the mutual angles between the surface normal $n$, the viewing direction $v$, and the lighting direction $s$. In this case, it can be reduced to a 3D function.

#definition[Reflectance Equation][

The radiance $L_o(M,v)$ leaving point $M$ in direction $v$ is described by the *reflectance equation*:

$ L_o(M,v) = integral_(s in Omega) rho(M,v,s) L_i(M,s) (n^T s) dif s $
]

where the integral considers the radiance arriving at $M$ from all directions in the hemisphere above the surface, centred on the surface normal $n$.

The scalar product $n^T s$ accounts for the orientation of the surface with respect to the incoming light. Radiance is measured with respect to an area perpendicular to the light direction, while the actual surface is oriented according to $n$.

In principle, the reflectance equation should take into account both *direct and indirect illumination*. This would require considering the radiance arriving from every other surface visible from $M$. As a first approximation, however, only the *primary light sources* are considered.  

By the principle of superposition, the contribution of each source can be considered independently.

If the light source is assumed to be a distant point source, the integral reduces to a single contribution:

$ L_o(M,v) = rho(M,v,s) L_i(M,s) (n^T s) [n^T s >= 0] $

where $L_i(M,s)$ is the radiance emitted by the light source, $s$ is the direction from which $M$ sees the light source, and $n$ is the unit surface normal at $M$.

#definition[Iverson bracket][

The Iverson bracket $ [P]$ is a binary function:

$ [P] = cases(
1 & "if " P, 
0 & "otherwise"
) $

]

It ensures that only light arriving from directions forming an acute angle with the surface normal contributes to the illumination. 

=== Diffuse and Specular Reflection

The simplest BRDF is a *constant BRDF*, which describes a material that scatters light uniformly in all directions. 

#definition[Diffuse reflection equation][
This is called *diffuse reflection* and follows *Lambert's law*:

$ L_o(M) = rho(M) L_i(M,s) (n^T s) [n^T s >= 0] $
]

For a diffuse surface, the outgoing radiance $L_o(M)$ does not depend on the viewing direction. Therefore, a diffuse surface appears equally bright when observed from different angles.

The quantity $rho(M)$ is the *albedo* of the surface. It ranges from $0$ to $1$:

- $rho(M) = 0$: no light is reflected and the surface appears black;
- $rho(M) = 1$: all incident light is reflected, so the observed colour depends on the colour of the illumination.

At the opposite extreme is *specular reflection*, as produced by a perfect mirror. In this case, light is concentrated in a single direction. The reflected and incident rays lie in the same plane, and the *angle of reflection is equal to the angle of incidence*.

#note("For the purposes of computer vision, scene surfaces are often assumed to be approximately *diffuse*. Deviations from this model can then be treated as disturbances.")

=== Camera Sensor and Image Formation

In a real camera, the imaging sensor captures the light arriving from the scene and records it as an image. The sensor therefore measures the amount of light reaching each point of the image plane.

The physical dimensions of the image plane and the position of the sensor affect how the light from the scene is distributed over the image. Consequently, the measured image depends not only on the *geometry of the projection*, but also on the *amount of light reaching the sensor*.

The sensor represents the measured light using discrete elements called *pixels*. Each pixel stores a value related to the amount of light measured at its corresponding position on the image plane.

== Sampling Theorem and Quantization

Values change over time, and these changes can be modeled by a *signal*. These signals are *continuous in nature*, but they are often *band-limited*, meaning that they have a *maximum frequency*.

The *frequency interval* of a signal is the range of frequencies that it contains. A *band-limited signal* has a finite frequency interval, which means that it does not contain any frequency components above a certain threshold, and it is written as:

$ [0, f_max] $

However, in order to process these signals digitally, we need to convert them into a *discrete form*. This is where the *sampling theorem* comes into play.

#theorem[Pinhole Camera Model][
The *sampling theorem* states that, to accurately capture a signal, it must be sampled at a rate of at least *twice its highest frequency component*.

The *Nyquist sampling rate* is the minimum sampling rate required to avoid *aliasing*, and it is equal to twice the maximum frequency of the signal:

$ f_s >= 2 f_(max) $

This ensures that the original signal can be *reconstructed from its samples* without loss of information.
]

#note[This limit is theoretical, and in practice, we often sample at a higher rate to account for imperfections in the sampling process and to ensure accurate reconstruction. This is due to the nature of real-world signals and of the reconstruction filters used in the sampling process, which do not have a ideal response and an infinite slope, so we do sample like from 3 to 5 times the Nyquist rate.]

An *analog-to-digital converter (ADC)* is a hardware component used to convert a *continuous signal* into a *digital representation*. The ADC first *samples* the continuous signal at discrete time intervals. At each sampling instant, it measures the signal's *amplitude*, producing a sequence of samples that represents the original signal.

However, *sampling alone is not sufficient* to store the signal digitally. The amplitude values are continuous, so they must also be *quantized*.

The quantity $Delta y$, called the *amplitude of the least significant bit (LSB)*, represents the *smallest change in amplitude* that can be distinguished by the digital system. It determines the *resolution of the quantization process*, which maps continuous amplitude values to a finite set of *discrete levels*.

To perform *quantization*, the range of possible amplitude values is divided into a finite number of *intervals*, each corresponding to a specific *digital code*. The number of bits used for quantization determines the number of available *discrete levels*:

$ "levels" = 2^N $

where $N$ is the number of *bits* used in the quantization process.

Since the original amplitude is continuous while the digital representation is discrete, this *quantization process introduces an error* called *quantization error*, which affects the accuracy of the digital representation.

When we change the value of the *least significant bit (LSB)*, we change the *spacing between the discrete quantization levels*. A *smaller LSB value* results in *higher resolution*, allowing for a more precise representation of the original signal. Conversely, a *larger LSB value* reduces the resolution and increases the *quantization error*.

We cannot assume that images, whether *color or grayscale*, captured by a camera are perfect. The captured signal is affected by *noise* introduced by the camera's electronic components and by the environment. This noise is not necessarily negligible and should be considered as part of the *acquired signal*.

In particular, the noise entering the ADC can have an amplitude comparable to, or even larger than, the amplitude of the *LSB*. Therefore, the noise can significantly affect the resulting *digital representation* of the image.

A single complex signal can be represented as a combination of *sinusoidal signals*, each with a specific *frequency, amplitude, and phase*. The *Fourier transform* is a mathematical tool that allows us to analyze the *frequency content* of a signal by decomposing it into its constituent sinusoidal components.

Slower sinusoidal signals correspond to *lower frequencies*, while faster sinusoidal signals correspond to *higher frequencies*. The slower components generally contain more *energy*, while the faster components contain less energy. We are interested in the *lower-frequency components* because they are important for *image representation*. The higher-frequency components may be less important and can sometimes be *discarded*, depending on the *application* and its requirements.

#figure(
image("../images/1/frequency.png", width: 40%),
caption: [Schema of *frequency content*.]
)

#definition[Aliasing][
  *Aliasing* is a phenomenon that occurs when a signal is sampled at a rate lower than the Nyquist rate. It causes *different signals to become indistinguishable* when sampled, leading to *distortion* and *loss of information* in the reconstructed signal.
]

#figure(
image("../images/1/aliasing.png", width: 30%),
caption: [Schema of *aliasing*.]
)


When aliasing occurs, high-frequency components of the signal are *misrepresented* as lower-frequency components in the sampled data. This can result in *artifacts* and *visual distortions* in images, such as *moiré patterns* or *jagged edges*.

== Pinhole Camera Model

The geometric model of the camera that we will adopt is the so-called *pinhole* or *perspective model*. It consists of the *image plane* $Q$ and the *centre of projection* (*COP*) $C$, located at a distance $f$, called the *focal length*, from the image plane. The bundle of lines passing through $C$ is called the *projective bundle*.

#figure(
image("../images/1/pinhole.png", width: 60%),
caption: [Schema of the *pinhole* camera model.]
)

The line through $C$ orthogonal to $Q$ is the *principal axis*, and its intersection with $Q$ is the *principal point*. The plane $F$ parallel to $Q$ and containing $C$ is called the *focal plane*. Points on $F$ are projected to infinity on $Q$.

In the pinhole model, light rays coming from scene points pass through the centre of projection $C$ and intersect the image plane, producing the corresponding image points. Since the pinhole is extremely small, only a single ray from each scene point reaches the image plane.

The resulting image is *inverted* with respect to the scene. The focal length $f$ determines the scale of the projection: increasing $f$ makes objects appear larger and reduces the *field of view*.

The division by $Z$ produces the *foreshortening effect*: objects appear smaller as their distance from the camera increases.

Conversely, a point on the image plane defines a ray passing through $C$ and extending into the scene. This process is called *back-projection*. The position of the image plane determines the scale at which these projection rays are represented.

=== Simplified Pinhole Model 
The coordinate system in which the points of the three-dimensional space are 
represented is called the world (or object) coordinate system. 

Let us introduce the *camera reference frame*, a right-handed triplet (X, Y, Z) of 
axes centred in C and with the Z axis coincident with the principal axis. In this 
simplified model, the world reference frame is chosen coincident with the camera 
reference frame. 

We also introduce a reference frame (u,v) for the plane $Q$ centred at the principal 
point and with the axes u and v oriented as X and Y, respectively, as shown:

#figure(
image("../images/1/pinhole.png", width: 60%),
caption: [Schema of the simplified *pinhole* camera model.]
)

Now consider a point $M$ of coordinates $ bold(tilde(M)) = [X, Y, Z]^T$ in 3D space and let $m$
of coordinates $bold(tilde(m)) = [u, v]^T$ be its projection onto $Q$ through $C$. In the following,
unless otherwise noted, we will always use $tilde$ to denote Cartesian coordinates and
distinguish them from homogeneous coordinates.
By simple considerations on the similitude of triangles:

#figure(
image("../images/1/triangles.png", width: 45%),
caption: [Schema of the triangles used to derive the pinhole camera model.]
)
we arrive at the following relation:

$ f/Z = (-u)/X = (-v)/Y $

that is

$ cases(
  u = -f  X/F ,
  v = -f Y/F
) $

This is the perspective projection. The transformation in Cartesian coordinates is 
clearly non-linear because of the division by Z. 

Using homogeneous coordinate instead it becomes linear. 

Let therefore be:

$ bold(m) = mat(delim: "[", u; v; 1) quad "and" bold(M) = mat(delim: "[", X; Y; Z; 1) $

the homogeneous coordinates of m and M, respectively. 

#note("Note that by setting the last coordinate to 1, we have excluded the points at infinity (to include them we would have used a generic last component).")

So the equation for perspective projection, in 
this simplified case, rewrites:

$ Z mat(delim: "[", u; v; 1) = Z mat(delim: "[", -f(X/Z); -f(Y/Z); 1) = mat(delim: "[", -f X; -f Y; Z) = underbrace(
  mat(delim: "[",
    -f, 0, 0, 0;
    0, -f, 0, 0;
    0, 0, 1, 0
  ),
  "P"
) 
  mat(delim: "[",
    X; Y; Z; 1
  ) $

Switching to matrix notation: 
 

$ bold(m) = 1/Z P bold(M) $

or, also:

$ bold(m) #sym.tilde.eq P bold(M) $

where #sym.tilde.eq means “equal up to a scaling factor”. 

The matrix P represents the geometric model of the camera and is called *Perspective Projection Matrix (PPM)* or camera matrix. 

=== General Pinhole Model

A realistic camera model, describing the transformation from 3D coordinates to pixel coordinates, as well as the perspective transformation,

#figure(
image("../images/1/generic_camera.png", width: 55%),
caption: [General camera model.]
)

must take into account:

- The change of coordinates from metres in the sensor plane to pixels in the image.
- The change of coordinates between the camera reference frame and the world reference frame.

Moreover, instead of considering a fixed image plane in space, it is sometimes convenient to consider a *virtual image* associated with a plane lying in front of the pinhole, at the same distance from it as the actual image plane:

#figure(
image("../images/1/virtual.png", width: 60%),
caption: [Virtual image.]
)

This virtual image is not inverted, but is otherwise strictly equivalent to the actual image. Depending on the con#text, it may be more convenient to consider one or the other. The apparent size of objects depends on their distance from the camera.

=== Intrinsic Parameters
The transformation from the sensor coordinates to pixels is modelled by an affine transformation A that takes into account the translation of the origin at the upper
left corner, the independent rescaling of the u and v axes for changing the unit of
measurement from metres to pixels and the reversal of the direction of the axes:

$ A = mat(delim: "[", -k_u, 0, u_0; 0, -k_v, v_0; 0, 0, 1) $

where $(u_0,v_0)$ are the coordinates in pixels of the principal point and $k_u$ $(k_v)$ is the inverse of the effective pixel size along the direction u (v), measured in $m^(−1)$.

The matrix A transforms the coordinates from metres to pixels; hence, it
pre-multiplies the PPM, which becomes:

$ P = mat(delim: "[", -k_u, 0, u_0; 0, -k_v, v_0; 0, 0, 1) mat(delim: "[", -f, 0, 0, 0; 0, -f, 0, 0; 0, 0, 1, 0) =  mat(delim: "[", f k_u, 0, u_0, 0; 0, f k_v, v_0, 0; 0, 0, 1, 0)  = K[I_3, bold(0)] $

where

$ K = mat(delim: "[", f k_u, 0, u_0; 0, f k_v, v_0; 0, 0, 1) $

*K* is the matrix of intrinsic parameters, while [$I_3$, *0*] encodes the essence of the
perspective transformation, without any parameters. 

The most general K matrix includes also the skew angle $theta$ that corresponds to the angle between the u and v axes, that normally is $pi/2$:

$ K = mat(delim: "[", f k_u, (-f k_u) / (tan theta), u_0; 0, (f k_v) / (sin theta), v_0; 0, 0, 1) $

Let us define the focal length expressed in (horizontal) pixels $alpha_u = f k_u$, and the pixel aspect ratio $tau = k_v / k_u$, then the most general matrix of intrinsic parameters writes:

$ K = mat(delim: "[", alpha_u, (-alpha_u) / (tan theta), u_0; 0, (tau alpha_u) / (sin theta), v_0; 0, 0, 1) $

It has five degrees of freedom, for it depends on five intrinsic parameters:

$ alpha_u, u_0, v_0, tau, theta $

A reduced parametrization from five to one parameter can be obtained by making educated assumptions about some of them. Normally, it is safe to assume $theta = pi/2 = 90°$, as we implicitly did at the beginning, due to the fact that the image plane is typically perpendicular to the optical axis. Also, the pixels often have a square footprint, that is, $tau = 1$. Pushing this further, one could reduce the intrinsic parameters to the sole focal length $alpha_u$ by fixing the principal point $(u_0, v_0)$ at the centre of the image.

Although physically the image plane can only be behind the pinhole, it can ideally be placed in front of it, at the same distance $f$, obtaining the so-called *positive image*. This image has the same size as the negative image but is not inverted.


#figure(
image("../images/1/pinhole_imgs.png", width: 60%),
caption: [Schema of the positive and negative images.]
)


The choice between positive and negative image is only a convention: it corresponds to changing the sign of the focal length $f$.

So far, we have considered the real camera model, with negative focal length $-f$, where the image plane is behind the pinhole and the image is inverted. 

Since digital cameras produce non-inverted images, we will adopt the *positive focal length* model $+f$ from now on.

With this convention, the intrinsic parameters satisfy $K_11 < 0$ and $K_22 < 0$.

The *field of view* is the _opening angle_ of the pyramid of vision. The pyramid of vision is the region of space that can be seen by the camera: its vertex is at the *COP (Centre of Projection)*, and it extends outward along the optical axis, encompassing all the points of the world that can be imaged by the camera.

The image plane forms the base of this pyramid, while the COP is its vertex. The distance between the COP and the image plane is the focal length $f$.

#figure(
image("../images/1/pyramid.png", width: 45%),
caption: [Schema of the pyramid of vision.]
)

Since the image is generally rectangular, the pyramid of vision has two opening angles: one horizontal and one vertical. The horizontal field of view $nu$, for example, is related to the focal length $alpha_u$ and the image width $w$ by:

$ nu = 2 arctan(w / (2 alpha_u)) $

and conversely:
 
$ alpha_u = w / (2 tan(nu/2)) $

Focal length and field of view are related, but the *second* is a more intuitive parameter than focal length in pixels. 

A reasonable range for $nu$ is approximately $15°$ to $135°$.

=== Roto-translation Model

To describe the translation and rotation of a camera in space, we first introduce the concept of a *rigid body*.

#definition[Rigid Body][
A rigid body is an ideal solid object in which the distance between any two points remains constant, regardless of the forces applied to it. Its shape and dimensions do not change, and its motion in three-dimensional space can be described by a combination of *translation* and *rotation*.
]

An articulated body, in contrast, consists of multiple rigid parts connected by joints, which allow specific relative motions between the parts.

In our con#text, we can consider the camera as a rigid body, since its shape and dimensions remain constant during movement.

Let's attach a reference frame to the camera, called a *body-attached reference frame*. Its position and orientation remain fixed with respect to the camera.

#figure(
image("../images/1/attached_body.png", width: 25%),
caption: [Schematic representation of a body-attached reference frame.]
)

In the figure, the reference frame $(x_b, y_b, z_b)$ is attached to the rigid body, with its origin at a specific point on the body. Its axes move together with the camera, so the body's position and orientation relative to this frame remain constant.

Now, consider an independent reference frame, called the *world reference frame*, which does not move with the camera.

Our goal is to describe the camera's position and orientation relative to the world reference frame. To do so, we introduce the *rototranslation model*, which combines rotation and translation to express the relationship between the two reference frames.

==== Degrees of Freedom

#definition[Degrees of Freedom][
Degrees of freedom (DoF) are the number of independent parameters required to describe the configuration of a system. A rigid body in three-dimensional space has six degrees of freedom: three translational movements along the $X$, $Y$, and $Z$ axes, and three rotations around these axes.
]

To describe a point attached to a rigid body in the world reference frame, we need three parameters for its coordinates in the body-attached reference frame and six parameters for the rototranslation between the two reference frames. Therefore, nine parameters are involved in the description, but the rigid body's degrees of freedom remain six.

The additional three parameters specify the point's position relative to the body, rather than an independent motion of the body.

#note[
A free rigid body in 3D space has six degrees of freedom, regardless of whether it is moving or stationary. If its motion is constrained, the number of independent degrees of freedom may be lower.

In 2D space, a rigid body has three degrees of freedom: two translations along the $X$ and $Y$ axes and one rotation around the axis perpendicular to the plane.
]

==== Unit Vectors

The orientation of a rigid body in three-dimensional space can be described by expressing the unit vectors of its body-attached reference frame in the world reference frame.

Let $i$, $j$, and $k$ denote the unit vectors along the three axes of the body-attached reference frame, expressed in world coordinates. Since the reference frame is orthonormal, these vectors have unit length and are mutually orthogonal.

Given two orthogonal unit vectors, the third can be obtained using their *cross product*. For a right-handed coordinate system, the following relations hold:

$ i = j times k $

$ j = k times i $

$ k = i times j $

The order of the operands is important because reversing the order of a cross product reverses the direction of the resulting vector. These relations ensure that the three unit vectors form a right-handed orthonormal basis.

#figure(
image("../images/1/r_hand.png", width: 30%),
caption: [Right-handed coordinate system.]
)

==== Roto-translations in 2D

Let the frame $X' O' Y'$ be translated with respect to the frame $X O Y$ by the vector $(X_0, Y_0)$ and rotated by an angle $alpha$ with respect to $X O Y$.

Given a point $(x', y')$ expressed in the frame $X' O' Y'$, its coordinates in $X O Y$ are:

$ x = X_0 + x' cos alpha - y' sin alpha $

$ y = Y_0 + x' sin alpha + y' cos alpha $

#figure(
  image("../images/1/2d_rt.png", width: 40%),
  caption: [Roto-translation in 2D.],
)

The unit vector along the $X'$-axis has positive components along both $X$ and $Y$:

$ arrow(e)_(x') = mat(delim: "[", #text(fill: orange)[$cos alpha$] ; #text(fill: purple)[$sin alpha$]) $

The unit vector along the $Y'$-axis points upward and to the left. Therefore, its component along $X$ is negative, while its component along $Y$ is positive:

$ arrow(e)_(y') = mat(delim: "[", #text(fill: orange)[$-sin alpha$] ; #text(fill: purple)[$cos alpha$]) $

By combining the translation with the contributions of the two rotated unit vectors, we obtain the coordinates of the point $(x', y')$ in the frame $X O Y$:

$ x = X_0 + x' #text(fill: orange)[$cos alpha$] - y' #text(fill: orange)[$sin alpha$] $

$ y = Y_0 + x' #text(fill: purple)[$sin alpha$] + y' #text(fill: purple)[$cos alpha$] $

We can also represent the roto-translation using homogeneous coordinates:

$ mat(delim: "[", x; y; 1) =
  mat(delim: "[",
    #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$], X_0;
    #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$], Y_0;
    0, 0, 1
  )
  mat(delim: "[", x'; y'; 1) $

The transformation can be expressed in terms of the rotation matrix $R$ and the translation vector $T$:

$ R = mat(delim: "[",
  #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$];
  #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$]
) $

$ T = mat(delim: "[", X_0; Y_0) $

The corresponding homogeneous transformation matrix $A$ is:

$ A = mat(delim: "[", R, T; bold(0)^T, 1) =
  mat(delim: "[",
    #text(fill: orange)[$cos alpha$], #text(fill: orange)[$-sin alpha$], X_0;
    #text(fill: purple)[$sin alpha$], #text(fill: purple)[$cos alpha$], Y_0;
    0, 0, 1
  ) $

Therefore, given a point $P' equiv (x', y', 1)$ expressed in the $X' O' Y'$ reference frame, its coordinates $P equiv (x, y, 1)$ in the $X O Y$ reference frame are obtained by applying the transformation:

$ P = A P' $

Conversely, given a point $P equiv (x, y, 1)$ expressed in the $X O Y$ reference frame, its coordinates $P' equiv (x', y', 1)$ in the $X' O' Y'$ reference frame are obtained using the inverse transformation:

$ P' = A^(-1) P $


==== Euler Angles

There are several ways to represent a rotation in three-dimensional space. One common approach is to combine three elementary rotations about the axes of a reference frame. These rotations are described by the *Euler angles*:

- *Roll* $phi$: rotation about the $x$-axis.
- *Pitch* $theta$: rotation about the $y$-axis.
- *Yaw* $psi$: rotation about the $z$-axis.

#figure(
  image("../images/1/aircraft.png", width: 40%),
  caption: [Roll, pitch, and yaw angles of an aircraft.],
)

These angles are widely used in robotics and avionics to describe the orientation, or *attitude*, of a rigid body, such as an aircraft, in three-dimensional space. In the following, we adopt the roll-pitch-yaw convention, with the rotation matrix defined as $R = R_psi R_theta R_phi$.

#figure(
  image("../images/1/eulero.png", width: 70%),
  caption: [Euler angles and successive rotations.],
)

The image above illustrates the sequence of three intrinsic rotations (rotations performed with respect to the axes of the current, moving reference frame), using the classic $Z-X'-Z''$ convention:

1. *First rotation* (left): A rotation by an angle $Phi$ about the initial axis $Z_0$. This rotation moves the axes $X_0$ and $Y_0$ to their new positions $X_1$ and $Y_1$, while the rotation axis remains unchanged. This first transformation defines the intermediate reference frame.
2. *Second rotation* (center): A rotation by an angle $Theta$ about the *new* axis $X_1$. This rotation leaves the $X$ axis unchanged and tilts the axes $Y_1$ and $Z_0$ to their new positions $Y_2$ and $Z_2$. This step introduces the tilt or nutation of the system.
3. *Third rotation* (right): A final rotation by an angle $Psi$ about the new axis $Z_2$. This rotation moves the axes $X_1$ and $Y_2$ to their final positions $X_3$ and $Y_3$, while the $Z$ axis remains fixed.

This sequence of three successive rotations allows a rigid body to be oriented in any direction in three-dimensional space, starting from an initial reference frame (shown in blue) and arriving at the final frame (shown in black).

==== Elementary Rotations in 3D

Each elementary rotation affects only the two coordinates in the plane perpendicular to its rotation axis, while the coordinate along that axis remains unchanged.

#figure(
  image("../images/1/3D_axes.png", width: 40%),
  caption: [Roll, pitch, and yaw angles of an aircraft.],
)

*Yaw* $psi$ represents the rotation about the $z$-axis, affecting the $x y$-plane. Its rotation matrix is

$ R_psi = mat(
  cos psi, -sin psi, 0;
  sin psi, cos psi, 0;
  0, 0, 1
) $

The $x$ and $y$ coordinates change, while $z$ remains unchanged.

*Pitch* $theta$ represents the rotation about the $y$-axis, affecting the $x z$-plane. Its rotation matrix is

$ R_theta = mat(
  cos theta, 0, sin theta;
  0, 1, 0;
  -sin theta, 0, cos theta
) $

The $x$ and $z$ coordinates change, while $y$ remains unchanged.

*Roll* $phi$ represents the rotation about the $x$-axis, affecting the $y z$-plane. Its rotation matrix is

$ R_phi = mat(
  1, 0, 0;
  0, cos phi, -sin phi;
  0, sin phi, cos phi
) $

The $y$ and $z$ coordinates change, while $x$ remains unchanged.

==== Properties and Composition of Rotation Matrices

Rotation matrices possess specific orthogonal properties. The transpose of a rotation matrix is equal to its inverse  :

$ R^T = R^(-1) $

Furthermore, applying a rotation by a negative angle $- theta.alt$ around any axis $k in {x, y, z}$ is mathematically equivalent to the transpose of the rotation matrix for the positive angle $ theta.alt$  :

$ R_k(- theta.alt) = R_k^T( theta.alt) $

When combining multiple rotations, the order of matrix multiplication is crucial because three-dimensional rotations are generally not commutative. The multiplication rule depends on the reference frame  :

- *Successive Frames:* The composition of successive rotations is obtained by postmultiplication of the rotation matrices, following the given order of rotations  . 
- *Fixed Frame:* The composition of successive rotations with respect to a fixed frame is obtained by premultiplication of the single rotation matrices in the order of the given sequence of rotations .

The notation used compactly describes how to transform the coordinates of a point across different reference frames:

#table(
  columns: (auto, auto, 1fr),
  table.hline(),
  stroke: none,
  table.header[Concept][Notation][Meaning],
  table.hline(),
  [Vectors], [$p^0, p^1, p^2$], [The superscript identifies the reference frame of the coordinates.],
  table.hline(),
  [Rotation matrices], [$R_2^1, R_1^0, R_2^0$], [The subscript is the source frame; the superscript is the destination frame.],
  table.hline(),
  [Transformation], [$p^1 = R_2^1 p^2$], [Transforms coordinates from frame 2 to frame 1.],
  table.hline(),
  [Composition], [$R_2^0 = R_1^0 R_2^1$], [Successive-frame rotations are composed by multiplying the matrices in sequence.],
  table.hline(),
)

A complete three-dimensional rotation can be represented by combining the three elementary rotations. With the chosen convention for successive frames, the resulting rotation matrix is obtained by multiplying the individual matrices in the following order:

$ R_(psi theta phi) = R_psi R_theta R_phi $

==== Roto-translation in 3D

Let $X Y Z$ be the original reference frame and $X' Y' Z'$ a second frame whose origin $O'$ is translated to the point $O' equiv (X_0, Y_0, Z_0)$ and whose orientation is described by the roll, pitch, and yaw angles.

Given a point $P' equiv (x', y', z')$ expressed in the frame $X' Y' Z'$, its coordinates $P equiv (x, y, z)$ in the original frame $X Y Z$ are obtained by applying the rotation matrix and the translation vector:

$ mat(x; y; z) = R_(psi theta phi) mat(x'; y'; z') + mat(X_0; Y_0; Z_0) $

Using homogeneous coordinates, the transformation can be written as

$ mat(x; y; z; 1) =
mat(
  R_(psi theta phi, 1 1), R_(psi theta phi, 1 2), R_(psi theta phi, 1 3), X_0;
  R_(psi theta phi, 2 1), R_(psi theta phi, 2 2), R_(psi theta phi, 2 3), Y_0;
  R_(psi theta phi, 3 1), R_(psi theta phi, 3 2), R_(psi theta phi, 3 3), Z_0;
  0, 0, 0, 1
)
mat(x'; y'; z'; 1)
$

The resulting $4 times 4$ matrix combines rotation and translation into a single homogeneous transformation, allowing points to be converted between reference frames through a single matrix multiplication. 

=== Extrinsic Parameters 

To account for the fact that—in general—the world reference frame does not 
coincide with the camera reference frame, we must introduce a coordinate change 
consisting of a direct isometry, that is, a rotation

$ R in "SO(3)" $

followed by a translation *t*.

Let us denote by $M_c$ the homogeneous coordinates of a point in the camera coordinate system and *M* the homogeneous coordinates of the same point in 
the world coordinate system. 

We can therefore write:

$  M_c = G M $

where:

$ G = mat(delim: "[", R, bold(t); 0, 1) $

The matrix G encodes the exterior orientation (position and angular attitude) 
of the camera with respect to the world reference frame. 

The matrix $G$ combines the rotation and translation into a single homogeneous transformation:

$
G = mat(
delim: "[",
r_11, r_12, r_13, t_x;
r_21, r_22, r_23, t_y;
r_31, r_32, r_33, t_z;
0, 0, 0, 1
)
$

where $R in "SO(3)"$ describes the orientation of the camera reference frame with respect to the world reference frame, while $bold(t) = (t_x, t_y, t_z)^T$ describes the translation between the two origins.

Therefore, for a point $M = (X, Y, Z, 1)^T$ in the world reference frame:

$
M_c = G M =
mat(
delim: "[",
r_11, r_12, r_13, t_x;
r_21, r_22, r_23, t_y;
r_31, r_32, r_33, t_z;
0, 0, 0, 1
)
mat(
delim: "[",
X;
Y;
Z;
1
)
=

mat(
delim: "[",
r_11 X + r_12 Y + r_13 Z + t_x;
r_21 X + r_22 Y + r_23 Z + t_y;
r_31 X + r_32 Y + r_33 Z + t_z;
1
).
$

Thus, the transformation can be interpreted as a rotation followed by a translation:

$
M_c = R M + bold(t).
$

The rows of $R$ correspond to the $X$, $Y$, and $Z$ axes of the camera reference frame expressed in the world coordinate system.

By appropriately parameterising the rotation R, the exterior 
orientation of the camera is encoded by six extrinsic parameters: 
- Three Euler angles:
$ omega, phi, kappa $ 
that specify the rotation
- Three components:
$ t_1, t_2, t_3 $ 
that specify the translation. 

Combining the intrinsic and extrinsic parameters, we obtain the complete camera model:
$ bold(m) tilde.eq K[I_3, bold(0)] bold(M_c) = K[I_3, bold(0)] G bold(M) $

and therefore

$ bold(P) = K[I_3, bold(0)] G $

This is the most general form of the perspective projection matrix: $G$ encodes the *extrinsic parameters* (or *exterior orientation*) of the camera, while $K$ contains its *intrinsic parameters*. The matrix $[I_3, bold(0)]$ represents the perspective projection from camera coordinates to *normalised image coordinates*.

By substituting the extrinsic transformation $G$ into the projection matrix, we can rewrite the perspective projection matrix as

$ P = K [I_3, bold(0)] G = K [R, bold(t)]. $

By letting;

$ R = mat(delim: "[", bold(r)_1^T; bold(r)_2^T; bold(r)_3^T) "e" bold(t) = mat(delim: "[", t_1; t_2; t_3) $

we get the following expression for P as a function of the elements of the matrices
K and G: 

$ P = mat(
  delim: "[",
  alpha_u bold(r)_1^upright(T) + u_0 bold(r)_3^upright(T), quad alpha_u t_1 + u_0 t_3;
  alpha_v bold(r)_2^upright(T) + v_0 bold(r)_3^upright(T), quad alpha_v t_2 + v_0 t_3;
  bold(r)_3^upright(T), t_3
). $

The rotation matrix $R$ can be parameterised by the angles $omega$, $phi$ and $kappa$. A perspective projection matrix (PPM) has 12 entries, but only 11 degrees of freedom because it is defined up to an arbitrary non-zero scale factor: $P$ and $lambda P$ represent the same projection, due to the norm of $bold(r)_3$ which is one. These 11 degrees of freedom correspond to 5 intrinsic parameters and 6 extrinsic parameters.

#note[
The main coordinate systems introduced are:

- *World coordinates*: represent points in 3D space, denoted by $tilde(M) = (X,Y,Z)$.
- *Camera coordinates*: represent 3D points with respect to a reference frame centred at the camera's centre of projection (COP), denoted by $tilde(M_c) = (X_c,Y_c,Z_c)$.
- *Normalised image coordinates*: are measured in metres on the image plane, with origin at the principal point, and denoted by $tilde(q) = (x,y)$.
- *Image coordinates*: are measured in pixels, with origin at the upper-left corner of the image, and denoted by $tilde(m) = (u,v)$.
  ]

#figure(
image("../images/1/coordinate_systems.png", width: 70%),
caption: [Coordinate systems involved in camera modelling ]
)

=== Dissection of the Perspective Projection Matrix

Lets derive some properties of the perspective projection matrix $P$ and its components:

$ P = mat(
  delim: "[", bold(p)_1^T; bold(p)_2^T; bold(p)_3^T
) $

then:

$ bold(m) tilde.eq mat(
  delim: "[", bold(p)_1^T bold(M); bold(p)_2^T bold(M); bold(p)_3^T bold(M)
) = mat(
  delim: "[", bold(p)_1^T; bold(p)_2^T; bold(p)_3^T
) bold(M) $

so that we can rewrite the perspective projection equation of the  coordinates of $m = mat(delim: "[", u; v)$ as:

$ cases(
  u = (bold(p)_1^T bold(M)) / (bold(p)_3^T bold(M)), 
  v = (bold(p)_2^T bold(M)) / (bold(p)_3^T bold(M))
) $

The *focal plane* $F$ is defined by $bold(p)_3^T bold(M) = 0$ and contains the points that project to infinity, excluding the centre of projection (COP). Similarly, the planes $bold(p)_1^T bold(M) = 0$ and $bold(p)_2^T bold(M) = 0$ contain the points that project onto the image axes $u = 0$ and $v = 0$, respectively.

The COP $C$ is therefore the intersection of these three planes, so

$ bold(P C) = 0. $

Thus, $C$ belongs to the null space of $P$. Since $P$ has rank 3, the rank-nullity theorem implies that its null space has dimension one, defining the COP up to scale. The COP is the only point for which the perspective projection is not defined.

Partitioning the projection matrix and the homogeneous coordinates of the COP as

$ P = [tilde(P), bold(p)_4], quad bold(C) = [tilde(C), 1]^T $

the equation $P C = 0$ becomes

$ tilde(P) bold(tilde(C)) + bold(p)_4 = 0 $

from which

$ bold(C) = -tilde(P)^(-1) bold(p)_4. $

Finally, substituting $P = K[R,t]$ gives the relation between the COP and the translation component of the extrinsic parameters:

$ bar(C) = -R^T t. $

#note[
Although Euler angles $omega$, $phi$, $kappa$ and the translation $t$ provide a mathematically convenient parameterisation of the camera's exterior orientation, they are not very intuitive. Graphics libraries typically specify a camera through its *position*, a point indicating the viewing direction, and an *up* point defining the vertical direction. This provides a more intuitive way to place a camera in simulated experiments. The resulting parameters describe only the exterior orientation, $P = [R,t]$.
]

The *optical ray* of an image point $m$ is the line passing through the COP $C$ and all 3D points $M$ that project onto $m$.

Its parametric equation is

$ bold(M) = bold(C) + lambda mat(delim: "[", tilde(P)^(-1) bold(m); 0) quad lambda in RR union {infinity}. $

=== Radial Distortion

Real photographic objectives are complex optical systems made of non-thin lenses. Under the *orthoscopy condition*, the optical system can be simplified to the thin-lens model: the rays passing through the two nodal points are parallel, so the distance between them can be considered negligible.

When the orthoscopy condition is violated, the thin-lens model no longer perfectly describes the optical system. This produces a deviation from the ideal pinhole model, resulting in *radial distortion*, which causes image points to move along directions radiating from the principal point.

The standard model in computer vision defines *radial distortion* directly in normalised image coordinates. It maps the ideal coordinates $(x,y)$ to the observed distorted coordinates $(hat(x),hat(y))$:

$ hat(x) = x(1 + k_1 r^2 + k_2 r^4 + k_3 r^6 + dots) $
$ hat(y) = y(1 + k_1 r^2 + k_2 r^4 + k_3 r^6 + dots) $

where

$ r^2 = x^2 + y^2. $

The coefficients $k_i$ determine the amount of distortion. Increasing the polynomial degree allows a more accurate model, but using too many coefficients may cause the model to fit measurement noise rather than the actual distortion. In practice, one often uses only the first coefficient and rarely goes beyond the fourth.

We denote this mapping by $tilde(rho): RR^2 -> RR^2$:

$ tilde(rho)(mat(delim: "[", x; y)) = (mat(delim: "[", hat(x); hat(y))). $

To apply radial distortion to pixel coordinates, we first transform them into normalised image coordinates, apply the distortion, and then transform them back to pixel coordinates:

$ mat(delim: "[",
hat(u);
hat(v);
1
) = K rho(
K^(-1)
mat(delim: "[", 
u;
v;
1
)
). $

This order is important because the radial distortion model is defined in *normalised image coordinates*, not directly in pixels.

The inverse mapping, which transforms distorted coordinates back into ideal coordinates, is not generally convenient to express in closed form. Although one could analytically invert the polynomial, the resulting polynomial has a higher degree and may have poorly behaved coefficients, making the inversion unstable.

We therefore prefer a *numerical inversion*. For each distorted point $(hat(x),hat(y))$, we solve

$ tilde(rho)(mat(delim: "[", x; y)) - mat(delim: "[", hat(x); hat(y)) = bold(0). $

For example, with only one coefficient $k_1$, the system becomes

$ x + k_1 x^3 + k_1 x y^2 - hat(x) = 0 $
$ y + k_1 y^3 + k_1 x^2 y - hat(y) = 0. $

This is a non-linear system of two equations in the unknowns $x$ and $y$. It can be solved numerically, for example using the Gauss–Newton method, which requires the Jacobian of $tilde(rho)$.

For the single-coefficient model, the Jacobian is

$ D tilde(rho)(x,y) = mat(
1 + k_1(3x^2 + y^2), 2k_1 x y;
2k_1 x y, 1 + k_1(x^2 + 3y^2)
). $

The complete implementation can extend the Jacobian to higher-order coefficients. To undistort an image point in pixel coordinates, the procedure is therefore:

 $ bold("normalise the coordinates → invert the radial distortion numerically →") \ bold(" → transform back to pixel coordinates") $

#note[The inverse model is only used to correct sparse points. If, on the other hand, we intend to transform the whole image, the direct transformation is sufficient because backward mapping is used in that case.]

=== Tangential Distortion

Tangential distortion is caused by a misalignment between the optical elements and the image sensor. In an ideal camera, the lens optical axis is perpendicular to the image plane. However, small manufacturing imperfections or assembly errors can cause the lens and sensor to be slightly tilted or decentered. As a result, light rays do not intersect the image plane exactly as predicted by the ideal pinhole model.

Unlike radial distortion, which displaces points along directions radiating from the principal point, tangential distortion introduces a displacement that is not purely radial.

The standard model defines tangential distortion in normalised image coordinates. It maps ideal coordinates $(x,y)$ to distorted coordinates $(hat(x),hat(y))$:

$
hat(x) = x + 2p_1 x y + p_2(r^2 + 2x^2)
$

$
hat(y) = y + p_1(r^2 + 2y^2) + 2p_2 x y
$

where

$
r^2 = x^2 + y^2.
$

The coefficients $p_1$ and $p_2$ determine the magnitude and direction of the tangential distortion.

In practice, radial and tangential distortion are considered together. The complete distortion model becomes:

$
hat(x) = x(1 + k_1r^2 + k_2r^4 + dots) + 2p_1x y + p_2(r^2 + 2x^2)
$

$
hat(y) = y(1 + k_1r^2 + k_2r^4 + dots) + p_1(r^2 + 2y^2) + 2p_2x y
$

The mapping can still be denoted by $tilde(rho): RR^2 -> RR^2$, combining both radial and tangential effects.

To recover ideal coordinates from distorted ones, we can use the same numerical inversion procedure described for radial distortion. We solve

$
tilde(rho)(mat(delim: "[", x; y)) -
mat(delim: "[", hat(x); hat(y)) = bold(0)
$

using an iterative method such as Gauss–Newton. The Jacobian must now include the derivatives of both radial and tangential components.

#note[In most practical camera calibration applications, tangential distortion is modelled using only the two coefficients $p_1$ and $p_2$, while radial distortion is modelled using a polynomial with one or more coefficients. Both effects are estimated jointly during camera calibration.]

== Digital Imaging

In a digital camera, the image plane contains a silicon image sensor based on either *CCD* (Charge-Coupled Device) or *CMOS* (Complementary Metal-Oxide-Semiconductor) technology.

The sensor is an integrated circuit composed of an array of *photosensitive elements* that receive the light captured by the camera lens. Part of the incoming light is absorbed or reflected by the optical system, depending on its surface properties and refractive index, while the remaining light reaches the sensor. The photosensitive elements convert the absorbed light energy into *electrical charge*, whose amount depends on the intensity of the incident light and the exposure time.

From a modeling point of view, the sensor provides measurements that software can process as program variables. Through *sampling*, the continuous light distribution of the scene is converted into a discrete representation and stored in memory as a matrix.

The photosensitive elements are arranged in an $n times m$ array, while the resulting digital image is represented by an $N times M$ matrix. These dimensions do not necessarily coincide: each image pixel may correspond to a rectangular area on the sensor, called the *pixel footprint*, covering one or more sensor cells. Its effective size is typically on the order of $10^(-6)$ m.

Each matrix element represents a *pixel* (picture element). We denote by $I(u, v)$ the brightness value of the pixel at column $u$ and row $v$. In an 8-bit grayscale image, pixel values range from 0 to 255.

=== CCD Sensors

A *CCD* (Charge-Coupled Device) is an image sensor in which the electrical charges generated by photosensitive elements are physically transferred through the sensor toward a common output circuit.

#figure(
  image("../images/1/CCD0.png", width: 50%),
  caption: [CCD sensor array.]
)

==== CCD Readout Process

When photons strike the silicon, they generate electron-hole pairs through *photo-conversion*. The electrons accumulate in potential wells formed by electrical potentials applied to the sensor gates. The accumulated charge is proportional to the light received during the exposure time $T$.

Unlike CMOS sensors, CCDs do not normally convert the charge into a voltage independently at each pixel. Instead, the charge packets are progressively *shifted* between neighboring storage elements through *charge coupling*, controlled by clock signals.

The readout typically proceeds in two stages. First, an entire row of charges is transferred into the *vertical CCD registers*, which shift the charges toward a *horizontal CCD register*. The horizontal register then transfers the charges sequentially to the output amplifier.

#figure(
  image("../images/1/CCD.png", width: 50%),
  caption: [CCD readout process.]
)

The output amplifier converts each charge packet into an analog voltage proportional to the collected charge. An *analog-to-digital converter (ADC)* then converts the voltage into a digital value.

#figure(
  image("../images/1/CCD2.png", width: 35%),
  caption: [CCD pipeline.]
)

Two fundamental operations produce the digital image: *sampling* discretizes the spatial coordinates, while *quantization* maps the measured signal amplitudes to a finite set of intensity levels. For example, 8-bit quantization provides 256 possible values.

CCD sensors can support long exposure times, making them suitable for low-light applications such as astronomy. They typically expose the image simultaneously, allowing *global shutter* operation and avoiding the geometric distortions associated with rolling shutters.

In some CCD cameras, the sensor output is converted into an analog video signal before a *frame grabber* samples it and reconstructs the digital image.

==== Full-frame CCD

In a *full-frame CCD*, the entire sensor array is photosensitive. Incoming photons generate charges that are accumulated during the exposure.

At the end of the exposure, the accumulated charges are shifted vertically, row by row, into the *serial readout register*. Each row is then shifted horizontally to read out the individual pixels. This process is known as *progressive scan readout*.

A major disadvantage is *charge smearing*: while the charges are being transferred across the photosensitive area, incoming light can generate additional charges, contaminating the signal. To prevent this, a mechanical shutter is often used to cover the sensor during readout. However, mechanical shutters are relatively slow and have a limited lifetime.

Despite this limitation, full-frame CCDs offer a large photosensitive area and high light sensitivity. They are particularly suitable for applications involving spectrographic measurements or pulsed light sources, where a mechanical shutter may not be necessary.

==== Frame-transfer CCD

In a *frame-transfer CCD*, the sensor is divided into two regions:

- *Image area*: the photosensitive region where incoming photons generate and accumulate charges.
- *Storage area*: a light-shielded region used to temporarily store the acquired frame.

At the end of the exposure, the entire frame is rapidly transferred from the image area to the storage area. The image area can then begin a new exposure while the previous frame is read out from the storage area through the serial output register.

This architecture provides a high duty cycle, since the sensor can continue collecting light during readout. It also reduces charge smearing compared with full-frame CCDs, although some smearing can still occur during the transfer from the image area to the storage area.

Its main disadvantage is the need for an additional storage area, which increases the required sensor size and manufacturing cost.

#figure(
  image("../images/1/CCD3.png", width: 60%),
  caption: [Frame-transfer CCD architecture.]
)

==== Interline-transfer CCD

In an *interline-transfer CCD*, each column of photosensitive elements is adjacent to a vertical CCD register. These registers are covered by an opaque mask and act as temporary storage channels.

At the end of the exposure, the accumulated charges are rapidly transferred from the photodiodes into the adjacent vertical registers. The image area can then immediately begin a new exposure while the previous frame is read out.

This architecture enables almost simultaneous image acquisition and readout, significantly reducing charge smearing and allowing high frame rates. It can also provide an electronic shutter, without requiring mechanical components.

However, the vertical registers occupy part of the sensor surface, reducing the area available for light collection. This decreases the *fill factor* and consequently the sensor's sensitivity.

To compensate for this limitation, microlens arrays can be placed above the photodiodes to concentrate incoming light onto the photosensitive regions. Their effectiveness, however, depends on the illumination angle.

#figure(
  image("../images/1/interline.png", width: 50%),
  caption: [Interline-transfer CCD architecture.]
)


==== Color CCD Cameras

Color CCD cameras can use a single sensor covered by color filters. A common arrangement is the *Bayer pattern*, consisting of $2 times 2$ blocks with two green filters, one red filter, and one blue filter. Since each filtered pixel measures only one color component, the full-color image must be reconstructed.

Alternatively, *3-CCD cameras* use a beam splitter to separate the incoming light into red, green, and blue channels, each directed toward a dedicated CCD sensor. The three channels are then combined to produce a color image or video signal.

The fundamental characteristic of a CCD is the *sequential transfer of accumulated charge* toward a common output amplifier, followed by analog-to-digital conversion.

=== CMOS Image Sensor

A *CMOS* (Complementary Metal-Oxide-Semiconductor) image sensor is a digital image sensor in which each photosensitive pixel contains circuitry that allows its signal to be converted and read locally.

#figure(
  image("../images/1/CMOS.png", width: 50%),
  caption: [CMOS image sensor.]
)

A CMOS sensor consists of a rectangular array of pixels, each typically containing a photodiode and additional transistors. When photons strike the photodiode, they generate electron-hole pairs, and the resulting charge accumulates during the exposure.

Unlike a CCD, which transfers charge through the sensor toward a common output, a CMOS sensor typically converts the charge into a voltage locally at each pixel. This architecture is known as an *Active Pixel Sensor (APS)*.

==== CMOS Readout Process

The readout operates similarly to a matrix. The row-selection circuitry activates a particular row, and the signals are transferred to the corresponding *column circuits*. These circuits amplify and condition the signals before they are sampled and converted into digital values by an *analog-to-digital converter (ADC)*. Modern sensors may integrate the ADCs and additional processing circuitry directly onto the sensor chip.

#figure(
  image("../images/1/CMOS2.png", width: 65%),
  caption: [Typical CMOS image sensor readout.]
)

The main advantage of CMOS architecture is *selective and parallel readout*. Multiple columns can be processed simultaneously, and specific regions of the sensor can be accessed without necessarily reading the entire image. Local conversion and on-chip integration also help reduce power consumption and system complexity.

==== CMOS Shutter Types

Many CMOS sensors use a *rolling shutter*, in which successive rows are exposed or read at slightly different times. Consequently, moving objects or a moving camera can produce geometric distortions because different image regions correspond to different exposure times.

Other CMOS sensors implement a *global shutter*, in which all pixels begin and end their exposure simultaneously, avoiding these distortions.

==== Color Reconstruction and Image Processing

In color CMOS cameras using
#figure(
image("../images/1/fotodiodi.png", width: 65%),
caption: [Comparison of front-side and back-side illuminated CMOS image sensor architectures.]

)
#table(
columns: (1.2fr, 2fr, 2fr),
align: (left, left, left),
stroke: none,

table.hline(start: 0, end: 3, y: 0, stroke: 0.8pt),
table.hline(start: 0, end: 3, y: 1, stroke: 0.5pt),
table.hline(start: 0, end: 3, y: 5, stroke: 0.8pt),

[*Aspect*], [*Front-Side Illuminated (FSI)*], [*Back-Side Illuminated (BSI)*],

[*Structure*],
[Metal wiring layer is located above the photodiode layer.],
[Photodiode layer is located above the metal wiring layer.],

[*Light path*],
[Incident light must pass through the metal wiring grid before reaching the photodiodes.],
[Light reaches the photodiodes directly, unobstructed by the wiring.],

[*Advantages*],
[• Mature and well-established design.\ 
• Simpler and more cost-effective manufacturing process.],
[• Higher quantum efficiency and sensitivity.\ 
• Better low-light performance.\ 
• Less vignetting and wider angle of incidence.],

[*Disadvantages*],
[• Part of the incoming light is blocked or reflected by the metal wiring, reducing quantum efficiency.\ 
• Lower sensitivity in low-light conditions.\ 
• Greater tendency for vignetting.],
[• More complex manufacturing process, requiring wafer thinning.\ 
• Higher production costs.\ 
• Greater risk of crosstalk between adjacent pixels.],
)

=== Shutter Distortion

The term *rolling shutter distortion* refers to image artifacts caused by capturing different rows of an image at different times. This can produce bent vertical lines or a *jello effect* when imaging fast-moving objects or moving the camera.

CCD sensors traditionally use *global shutter* operation, capturing the entire image simultaneously. Many CMOS sensors use a *rolling shutter*, although global-shutter CMOS sensors are also available.

=== HDR (High Dynamic Range)

Image sensors have a limited *dynamic range*, defined as the ratio between the maximum and minimum measurable light intensities. When a scene contains both bright and dark regions, details may be lost through overexposure or underexposure.

*High Dynamic Range (HDR)* imaging extends the range of intensities represented in an image through multiple exposures or specialized sensor architectures.

#figure(
  image("../images/1/exposure.png", width: 80%),
  caption: [Exposure levels in photography.]
)

==== Multiple-Exposure HDR

Multiple-exposure HDR combines images captured at different exposure times. Short exposures preserve details in bright regions, while long exposures capture details in dark regions. The images are merged to produce a wider dynamic range.

#figure(
  image("../images/1/dual_exposure.png", width: 50%),
  caption: [Exposure fusion in HDR imaging.]
)

The main limitation is motion between exposures, which can introduce artifacts. Specialized sensors can capture multiple exposure levels simultaneously to reduce this problem.

==== Single-Exposure HDR

Single-exposure HDR captures a wide range of intensities from a single exposure, using specialized pixel readout and processing techniques.

The resulting measurements must be mapped to a finite digital range. A *linear mapping* distributes digital values uniformly across the input range, but may provide insufficient precision for dark regions.

Alternatively, *logarithmic* or *linear-logarithmic mapping* compresses the dynamic range, allowing a wider range of intensities to be represented with limited digital precision.

#figure(
  image("../images/1/singleExposureCompression.png", width: 45%),
  caption: [Single-exposure HDR imaging.]
)

==== Dual-Gain Sensors

A *dual-gain sensor* reads each pixel using two gain settings. *Low gain* preserves details in bright regions by providing greater signal capacity, while *high gain* improves sensitivity to weak signals in dark regions. Combining both measurements produces an image with an extended dynamic range.

==== Photon Counting

*Photon counting* extends the measurable range by counting incoming photons rather than relying exclusively on a single charge-accumulation cycle.

When a pixel reaches its capacity, its accumulated charge can be recorded and the pixel reset to continue counting. The total measurement can combine complete accumulation cycles with the final partial cycle.

For example, the accumulated signal can be represented conceptually as

$2n + 0.5m$

where $n$ represents the number of complete accumulation cycles and $m$ represents the contribution from a partial cycle.

This technique can extend the measurable dynamic range beyond the capacity of a single accumulation cycle, provided the sensor supports photon counting or equivalent charge-counting circuitry.

== Cameras

A digital camera sensor measures the intensity of incoming light, but a single photosensitive element cannot directly distinguish between different colors. To capture color information, most cameras use a *color filter array (CFA)* placed over the sensor.

=== Sensor models
For simplicity, we restrict our attention to black-and-white CCD cameras.
 
The number $I$ of electrons recorded at the cell located at row $r$ and column $c$ of a CCD array can be modeled as $ I(r,c)=T integral_lambda integral_(p in S(r,c)) E(p,lambda)R(p) q(lambda) d p space d lambda $
where $T$ is the electron-collection time and the integral is calculated over the spatial domain $S(r, c)$ of the cell and the range of wavelengths to which the CCD has a nonzero response.
In this integral:
- $E$ is is the power per unit area and unit wavelength arriving at the point $p$
-  $R$ is the spatial response of the site
-  $q$ is the quantum efficiency of the device 
#definition[Quantum efficiency of a device][The quantum efficiency of a device is the number of electrons generated per unit of incident light energy.

The quantum efficiency $(q(lambda))$ is the probability that an incident photon is absorbed in the sensor's depletion region, where it can generate a detectable electrical charge.]

#note[In a front-illuminated CCD, incoming X-ray photons must first pass through the gate electrodes, oxide layer and possible anti-reflection coating. These structures form a dead zone, where photons may be absorbed without contributing to the detected signal.

The absorption length increases with photon energy. Therefore, higher-energy X-rays are more likely to pass through the dead zone without being absorbed in the depletion region, reducing $q(lambda)$.]
In general, both $E$ and $q$ depend on the light wavelength $lambda$, and $E$ and $R$ depend on the point location $p$ within $S(r, c)$.

The output amplifier of the CCD transforms the charge collected at each site into a measurable voltage. In most cameras, this voltage is then transformed into a low-pass-filtered (generally a mean) video signal by the camera electronics with a magnitude proportional to $I$.
The analog image can be once again transformed into a digital one using a frame grabber that spatially samples the video signal and quantizes the brightness value at each image point or pixel (from picture element).
#figure(
	image("../images/1/quantumEfficiency.png",width: 40%),caption: [quantum efficiency of Hubble camera 2]
)
In addition to this, we can create a diagram that shows us the relation between the amount of energy incoming into the device (independently of the wavelength) and the "amount" of signal coming out of the device, the so-called *in/out diagram*. 
Of course, we ideally want it to be linear.


=== Bayer Filter

The most common CFA is the *Bayer filter*, which assigns a color filter to each pixel according to a repeating pattern of red, green, and blue filters. A typical Bayer pattern contains twice as many green elements as red or blue elements:

$
mat(
R, G;
G, B
)
$

The idea of a Bayer filter is to *filter the different RGB wavelengths* using a mosaic of color filters, so that each photosensitive element measures only one color component. The higher number of green elements reflects the greater sensitivity of the human visual system to luminance information.

#figure(
image("../images/1/bayern_filter.png", width: 40%),
caption: [Bayer filter pattern.]
)

Since each sensor element measures only one color component, the other two components are missing at each pixel. In fact we are sub-sampling the color information. These missing values must be estimated from neighboring pixels using a process called *demosaicing*, which interpolates the missing color components based on the surrounding pixels.

After demosaicing, the three estimated color components are combined to produce a full RGB image, where each pixel is represented by three values corresponding to the red, green, and blue channels.

#figure(
image("../images/1/interplation.png", width: 65%),
caption: [Comparison of a Bayer-filtered image and the result of demosaicing.]
)

In *color imaging*, the resulting pixel values are typically affected by noise, which can also affect the least significant bits (LSBs) of the digital representation.

Each color filter does not have a single transmittance value for red, green, and blue light. Instead, it has a *spectral response curve* that describes how much light of each wavelength is transmitted through the filter. The spectral response curves of the red, green, and blue filters are designed to provide sensitivity to different portions of the visible spectrum, approximately corresponding to the three RGB channels.

However, using color filters comes at a cost. A grayscale sensor can exploit a larger portion of the incoming light, whereas a Bayer filter allows only a portion of the light to reach each photosensitive element. The remaining light is rejected by the filter. Consequently, for the same illumination and sensor technology, a grayscale image can generally achieve a higher *signal-to-noise ratio (SNR)* than an individual color channel of a Bayer-based camera, since more photons contribute to the measured signal.

=== (3)-CCD Cameras
An alternative to using a Bayer filter is to use three separate CCD sensors, one for each color channel. In a *3-CCD camera*, a prism splits the incoming light into three components according to wavelength, directing the red, green, and blue light to separate sensors.

Each CCD therefore receives light corresponding to a single color channel and captures a complete-resolution image for that channel. The three images are then combined to produce the final RGB image.

Unlike a Bayer-based camera, a 3-CCD system does not require *demosaicing*, since every pixel location is directly measured in all three color channels. This generally provides higher color accuracy and avoids the spatial interpolation artifacts associated with Bayer filters.

The main disadvantage is the increased complexity, size, and cost of the optical system, since three sensors and a beam-splitting prism are required.

And the costs of such a system are significantly higher than those of a single-sensor Bayer-filter camera, making it less common in consumer applications. However, 3-CCD cameras are still used in professional video and broadcast applications where color fidelity is critical.

#figure(
image("../images/1/3CCD.png", width: 40%),
caption: [3-CCD filter vs Bayer filter.]
)

It is obvious that the 3-CCD system is more complex and expensive, but this doesn't mean that the prism does not absorb some light. In fact, the prism is not perfectly transparent, and some light is lost in the splitting process. However, the loss is generally less than that of a Bayer filter, which blocks a significant portion of the light for each color channel.

=== Stacked sensors (Foveon)

Three different layers of sensors are stacked on top of each other, with each layer sensitive to a different range of wavelengths (red, green, or blue). This allows for full-color capture at each pixel location without the need for demosaicing. Stacked sensors can provide high color fidelity and resolution, but they can be more complex and expensive to manufacture compared to traditional single-layer sensors with color filter arrays.

#figure(
image("../images/1/foveon.png", width: 50%),
caption: [Foveon sensor structure vs. Bayer filter.]
)

=== 3D Cameras and Time-of-Flight (ToF) Cameras

A *3D camera* is a multi-channel camera that acquires not only the intensity and/or color of the light, but also the *depth* of the scene, assigning a distance value to each pixel.

They are also commonly called RGB-D cameras, where the D stands for depth. They can therefore be regarded as a 4-channel imaging system:

$ (R, G, B, D) $

Depth can be obtained using different techniques, such as stereo vision, structured light, and *Time-of-Flight (ToF)*.

A ToF camera actively illuminates the scene with infrared (IR) light and measures the delay or phase shift of the light reflected by the objects. The illumination is not a single narrow ray: the infrared emitter illuminates a *field of view*, so a large number of scene points are measured simultaneously, with the depth sensor producing a distance estimate for each pixel.

For a light pulse, the distance $d$ is ideally given by

$ d = (c t) / 2 $

where $c$ is the speed of light and $t$ is the round-trip travel time. The factor $2$ accounts for the fact that the light travels from the camera to the object and then back to the sensor.

In practice, most consumer ToF cameras use *Amplitude-Modulated Continuous-Wave (AMCW) ToF*. Instead of measuring the extremely short travel time of an individual pulse directly, the intensity of the emitted infrared light is periodically modulated. The sensor detects the reflected signal and estimates its *phase shift* relative to the emitted signal. This phase difference is related to the time delay and therefore to the distance of the object. The result is a *depth map*, in which each pixel contains an estimated distance from the camera.

#figure(
image("../images/1/tof.png", width: 30%),
caption: [Time-of-Flight (ToF) camera.]
)

The main advantage of ToF cameras is that they provide their own illumination. They can therefore operate even in low-light conditions, unlike passive techniques such as stereo vision. However, the measurement is affected by several practical limitations.

First, ambient infrared light, especially sunlight, can interfere with the emitted signal and reduce the accuracy of the depth measurement. Second, the reflectivity and optical properties of the observed surfaces affect the amount of light returned to the sensor: very dark or highly reflective surfaces can therefore be difficult to measure reliably. Another important problem is *multipath interference*. This occurs when the emitted light reaches the sensor through multiple optical paths, for example after being reflected by different surfaces. The sensor then receives a combination of signals corresponding to different path lengths, which can produce an incorrect depth estimate.

A further limitation is the finite spatial resolution of ToF sensors. Since the depth measurement is performed over an array of pixels, the depth map generally has a lower spatial resolution than a conventional high-resolution RGB image. The depth and RGB images must therefore often be calibrated and registered with each other before they can be combined into a single RGB-D representation.

The measurement is also challenging because light travels extremely fast. For example, for an object at a distance of $1$ meter, the round-trip travel time is only approximately $6.67$ nanoseconds. Directly measuring such a short interval requires extremely fast electronics and very precise timing. AMCW ToF avoids the need to measure this interval directly, but it still requires accurate phase measurements and synchronization between the emitter and the sensor.

=== LiDAR vs ToF Cameras

ToF cameras should be distinguished from *LiDAR (Light Detection and Ranging)* systems, although both technologies use active illumination and the time of flight of light to estimate distance. A typical LiDAR system emits highly directional laser light, often in the form of individual pulses or a rapidly scanned beam, and determines the distance of specific points by measuring the return time of the laser signal. By scanning the beam over the scene, a LiDAR system can progressively build a 3D point cloud.

A ToF camera, in contrast, generally illuminates a *large portion of the scene simultaneously* using a diffuse or wide-angle infrared source and measures the returned signal with a 2D sensor array. It therefore produces a dense depth map directly, with a depth value associated with each pixel. The two technologies can consequently be summarized as follows: LiDAR typically provides highly accurate and long-range geometric measurements through directional laser illumination and scanning, whereas ToF cameras are designed to obtain dense depth information over a field of view in real time.

The distinction is also relevant in terms of cost and complexity. Conventional RGB cameras are relatively inexpensive because they only need to measure the intensity and color of incoming light. ToF cameras require additional infrared emitters, specialized depth sensors, optical filters, synchronization electronics, and signal-processing hardware, making them more expensive than ordinary RGB cameras. LiDAR systems are generally more complex and can be considerably more expensive, especially when they require high measurement accuracy, long range, fast scanning, or mechanical and optical components for beam steering. However, compact solid-state and automotive-oriented LiDAR technologies have progressively reduced the cost of some LiDAR systems.

ToF cameras are therefore particularly attractive when *dense, real-time depth* is required at relatively short or moderate distances, while LiDAR is often preferred when *longer range, higher geometric accuracy, or sparse but precise 3D measurements* are required.

In a conventional RGB camera, the sensor captures intensity and color information independently for each pixel, without directly measuring the distance of objects in the scene. In a ToF camera, the infrared emitter and depth sensor operate as a synchronized system: the emitter illuminates the scene with modulated infrared light, and the sensor detects the reflected signal and measures its phase shift to estimate the distance. A separate RGB sensor can then acquire the color image, which is geometrically registered with the depth map to produce a synchronized RGB-D representation of the scene.

ToF cameras are used in applications such as object detection and tracking, gesture recognition, robotics, augmented reality, indoor mapping, and 3D reconstruction. Their combination of active illumination, dense depth measurements, compact size, and real-time operation makes them particularly suitable for consumer electronics and interactive systems.

=== Kinect Cameras

#figure(
image("../images/1/kinect.png", width: 30%),
caption: [Kinect 1, 2 , and Azure Kinect.]
)

The *Kinect 1* is a *structured-light camera*. It projects a known infrared pattern onto the scene and captures its deformation with an infrared camera. By analyzing this deformation, the system estimates the depth of each pixel. It was one of the most successful consumer-grade 3D cameras based on structured light.

The *Kinect 2* instead uses a *Time-of-Flight (ToF)* sensor. It emits modulated infrared light and estimates depth from the phase shift of the reflected signal, providing a depth map without relying on a projected pattern.

The *Azure Kinect* also uses *Time-of-Flight (ToF)* technology for depth sensing. It combines the depth sensor with RGB cameras and other sensors, providing a more advanced RGB-D imaging system designed for applications such as robotics, computer vision, and human tracking.

#figure(
  grid(
    columns: 2,
    image("../images/1/azure_k1.png", width: 100%),
    image("../images/1/azure_k2.png", width: 100%),
  ),
  caption: [Azure Kinect.]
)

=== Bloom Effect

The *bloom effect* is a phenomenon in digital imaging in which very bright regions of a scene appear to spread into neighboring pixels, producing a soft glow around intense light sources.

It occurs when the amount of incident light exceeds the sensor's capacity to store charge. The excess charge can spill from saturated pixels into adjacent pixels, causing them to record artificially high values.

Bloom is particularly common in *CCD sensors*, where charge may overflow from one photosensitive element into neighboring elements. This can produce vertical or horizontal streaks around very bright objects, depending on the sensor architecture.

Bloom should not be confused with optical blur or lens flare: it is primarily a *sensor-related artifact* caused by charge saturation and overflow.

=== Smear
Smear denotes the undesired bloom effect above and below the bright light source, caused by charges' accumulation of the light source during the vertical transfer process.

== Camera calibration

The camera projection matrix $P$ can be decomposed into the product of the intrinsic matrix $K$ and the extrinsic parameters $[R | bold(t)]$:

$ P = K [R | bold(t)] $

Camera calibration is the process of estimating the intrinsic parameters $K$ and the extrinsic parameters $R$ and $bold(t)$ from observations of a scene.

*Resection methods* estimate the camera parameters from correspondences between known 3D world points (*control points*) and their measured 2D image projections. By solving the perspective projection equations, the unknown camera parameters can be recovered.

The *Direct Linear Transform (DLT)* is a resection method that directly estimates the camera projection matrix, from which the intrinsic and extrinsic parameters can subsequently be derived.

Other calibration methods do not require known 3D coordinates for a general set of control points. In particular, Zhang's algorithm estimates the camera parameters from multiple views of a planar calibration pattern.

=== Single value decomposition

The *Singular Value Decomposition (SVD)* is a fundamental matrix factorization technique that decomposes a matrix $M$ into the product of three matrices:
$ M = U Sigma V^T $
where U and V are orthogonal matrices, and $Sigma$ is a diagonal matrix containing the singular values of M.

For instance U and V matrices have some well known properties, in fact orthogonal matrices are square matrices whose columns and rows are orthonormal vectors, in a more common way, the product between U(V) and $U^T(V^T)$ is the identity matrix, hence:
$  U^T U = I $ and $  V^T V = I $

Instead the $Sigma$ matrix contains on the main diagonal the singular values of M, which are the square roots of the eigenvalues of $M^T M$ or $M M^T$.

The singular values measure how much a matrix stretches space along particular orthogonal directions. The largest singular value corresponds to the direction of maximum stretching, while the smallest corresponds to the direction of minimum stretching.

The singular values are conventionally sorted in *descending order*, such that:
$ sigma_1 >= sigma_2 >= dots >= sigma_n $ 



This property is closely related to *Principal Component Analysis (PCA)*, which identifies the orthogonal directions that maximize data variance. In fact, applying SVD to a centered data matrix allows us to obtain the principal directions from the columns of $V$, while the squared singular values are proportional to the variance explained by each component. Retaining only the largest singular values and their corresponding singular vectors provides a low-rank approximation that preserves as much information as possible.


=== Tsai and Huang algorithm, 1984: Direct Linear Transform (DLT)

The camera projection equation relates a 3D world point to its corresponding 2D image point:

$ lambda mat(delim: "[", u; v; 1) = K mat(delim: "[", R | bold(t)) mat(delim: "[", X_w; Y_w; Z_w; 1) $

When the intrinsic matrix $K$ and the extrinsic parameters $R$ and $bold(t)$ are known, the projection of a 3D point onto the image plane can be computed directly.

In camera calibration, however, we are given several correspondences between known 3D world points and their measured 2D image coordinates. The objective is to estimate the camera projection matrix from these correspondences.

==== Direct Linear Transform (DLT)

The *Direct Linear Transform (DLT)* estimates the projection matrix by formulating the camera calibration problem as a homogeneous linear system. Instead of estimating the intrinsic and extrinsic parameters separately, it initially estimates the coefficients of the projection matrix directly.

Expanding the intrinsic and extrinsic parameters gives:

$
lambda mat(delim: "[", u; v; 1) =
mat(delim: "[", alpha_u, 0, u_0; 0, alpha_v, v_0; 0, 0, 1)
mat(delim: "[", r_11, r_12, r_13, t_1; r_21, r_22, r_23, t_2; r_31, r_32, r_33, t_3)
mat(delim: "[", X_w; Y_w; Z_w; 1)
$

The product of the intrinsic and extrinsic matrices can be represented by a $3 times 4$ projection matrix $M$:

$
M = K [R | bold(t)]
$

Therefore, the projection equation becomes:

$
lambda mat(delim: "[", u; v; 1) = M mat(delim: "[", X_w; Y_w; Z_w; 1)
$

Let $P = (X_w, Y_w, Z_w, 1)^T$ denote the homogeneous coordinates of a 3D world point. The projection equation can then be written as:

$
lambda bold(m) = M P
$

where $bold(m) = (u,v,1)^T$ represents the corresponding homogeneous image point.

The matrix $M$ contains 12 coefficients, but these do not represent 12 independent degrees of freedom. Since the projection equation is expressed in homogeneous coordinates, multiplying $M$ by any nonzero scalar does not change the resulting image coordinates. Therefore, one degree of freedom corresponds to the arbitrary global scale, leaving 11 independent degrees of freedom.

Although $M$ is defined in terms of the intrinsic and extrinsic parameters, DLT estimates its coefficients directly, without initially enforcing the physical constraints of the camera model. These include the zero-skew assumption, the orthogonality of the rotation matrix, and the relationship between the physical focal length and the sensor pixel sampling densities along the two axes, which determine the effective focal lengths expressed in pixels.

==== Linear formulation

Given $n$ correspondences between known 3D control points and their measured image projections, we want to estimate the projection matrix $M$.

Let the $i$-th 3D world point be represented by its homogeneous coordinates:

$
P_i = (X_(w,i), Y_(w,i), Z_(w,i), 1)^T
$

and let its corresponding image point be:

$
bold(m)_i = (u_i, v_i, 1)^T
$

The image coordinates of the control points can be obtained manually or through classical image-processing methods.

The projection equation for each correspondence is:

$
lambda_i bold(m)_i = M P_i
$

where $lambda_i$ is an unknown scale factor that may differ for each correspondence.

Let $m_1^T$, $m_2^T$ and $m_3^T$ denote the three rows of the projection matrix $M$. Then:

$
M = mat(delim: "[", m_1^T; m_2^T; m_3^T)
$

The projection equation can consequently be expanded as:

$
lambda_i mat(delim: "[", u_i; v_i; 1) =
mat(delim: "[", m_1^T; m_2^T; m_3^T) P_i
$

Converting the image coordinates from homogeneous to Cartesian coordinates gives:

$
u_i = (m_1^T P_i)/(m_3^T P_i)
$

$
v_i = (m_2^T P_i)/(m_3^T P_i)
$

Rearranging these equations eliminates the unknown scale $lambda_i$ and produces two homogeneous linear constraints for each 3D–2D correspondence:

$
(m_1^T - u_i m_3^T) P_i = 0
$

$
(m_2^T - v_i m_3^T) P_i = 0
$


To express these constraints as a matrix equation, we arrange the unknown coefficients into a 12-dimensional vector:

$
M_v = (m_1^T, m_2^T, m_3^T)^T
$

where each row of $M$ contributes four consecutive coefficients.

For a single correspondence, the two equations can be rewritten as:

$
mat(
-P_i^T, 0^T, u_i P_i^T;
0^T, -P_i^T, v_i P_i^T
) M_v =
mat(delim: "[", 0; 0)
$

The signs of the two rows can be reversed without changing the system. An equivalent formulation is:

$
mat(
P_i^T, 0^T, -u_i P_i^T;
0^T, P_i^T, -v_i P_i^T
) M_v =
mat(delim: "[", 0; 0)
$

For clarity, the individual coefficient rows are:

$
a_(x_i)^T = (P_i^T, 0^T, -u_i P_i^T)
$

$
a_(y_i)^T = (0^T, P_i^T, -v_i P_i^T)
$

For example, the first row can be explicitly expanded as:

$
a_(x_i)^T =
(
X_(w,i), Y_(w,i), Z_(w,i), 1,
0, 0, 0, 0,
-u_i X_(w,i), -u_i Y_(w,i), -u_i Z_(w,i), -u_i
)
$

The second row is constructed analogously, with the nonzero coefficients in the second and third blocks.

For $n$ point correspondences, the individual systems can be stacked into a single homogeneous linear system:

$
Q M_v = 0
$

where $Q$ is the $2n times 12$ coefficient matrix:

$
Q = mat(
P_1^T, 0^T, -u_1 P_1^T;
0^T, P_1^T, -v_1 P_1^T;
dots.v, dots.v, dots.v;
P_n^T, 0^T, -u_n P_n^T;
0^T, P_n^T, -v_n P_n^T
)
$

Each point correspondence contributes two equations because the third homogeneous image coordinate is used to eliminate the unknown scale.

The resulting system is homogeneous, so the zero vector is always a solution. However, the zero vector cannot represent a valid projection matrix. We therefore seek a nonzero solution, which is possible because the projection matrix is defined only up to scale.

==== Minimal solution

In theory, six 3D–2D point correspondences in a suitable geometric configuration are sufficient to estimate a general projective camera matrix.

The reason is that $M_v$ has 12 components but only 11 independent degrees of freedom. To obtain a unique non-trivial solution up to an arbitrary scale, the coefficient matrix $Q$ must have rank 11.

According to the rank-nullity theorem:

$
dim(ker(Q)) = 12 - "rank"(Q)
$

Therefore, when $Q$ has rank 11, its null space has dimension:

$
dim(ker(Q)) = 12 - 11 = 1
$

The null space consequently contains a single independent solution direction, corresponding to the estimated projection matrix up to scale.

Each 3D-to-2D point correspondence provides two independent equations. Since there are 11 independent unknowns, the theoretical minimum number of correspondences must satisfy:

$
2n >= 11
$

Therefore:

$
n >= ceil(11/2) = 6
$

At least *6 point correspondences* are required in a generic configuration.

However, the number of points alone does not guarantee a unique solution. Their geometric distribution must also ensure that $Q$ has the required rank. A common sufficient general-position condition is that no four of the six 3D control points are coplanar (Faugeras, 1993).

#note[Preconditioning improves the numerical accuracy of DLT by transforming the coordinates before estimation. It is generally recommended for image points. For 3D points, Hartley and Zisserman (2003) particularly emphasize its importance in shallow configurations, where depth variation is small relative to the camera distance.]

==== Overdetermined solution

For $n >= 6$ points, measurement noise and inaccuracies generally prevent all the equations from being satisfied exactly.

The DLT method therefore estimates the projection matrix by finding the *least-squares solution*, which minimizes the squared residual:

$
min_(M_v) norm(Q M_v)^2
$

subject to the normalization constraint:

$
norm(M_v)^2 = 1
$

The normalization constraint prevents the trivial zero solution and fixes the otherwise arbitrary scale of the estimated vector.

The solution can be computed using *Singular Value Decomposition (SVD)*. Specifically, the estimated vector $M_v$ is the right singular vector of $Q$ associated with its smallest singular value.

If the SVD of $Q$ is:

$
Q = U Sigma V^T
$

the solution is given by the last column of $V$, corresponding to the smallest singular value.

Equivalently, $M_v$ is an eigenvector of $Q^T Q$ corresponding to its smallest eigenvalue.

Indeed, for a unit-norm vector $M_v$:

$
norm(Q M_v)^2 = M_v^T Q^T Q M_v
$

Minimizing this quadratic form under the unit-norm constraint gives the eigenvector associated with the smallest eigenvalue of $Q^T Q$.

When the system is exactly determined and has rank 11, the smallest singular value is zero in exact arithmetic. In the presence of measurement noise, it is generally nonzero, and the corresponding right singular vector minimizes the algebraic residual.

Finally, reshaping the estimated 12-dimensional vector into a $3 times 4$ matrix yields the estimated projection matrix $M$.

==== Degenerate configurations

Having at least six point correspondences is a necessary count, not a guarantee of a unique or accurate solution. The points must have a suitable geometric distribution, and the resulting coefficient matrix must have sufficient rank.

Degenerate configurations include points lying on a single plane or along a single line. In particular, coplanar points do not provide enough information to determine a general 3D projective camera uniquely from a single view using the unrestricted DLT formulation.

#figure(
  image("../images/1/line_plane_points.png", width: 30%),
)

Another critical configuration is a *twisted cubic*, a smooth space curve of degree three. Point correspondences constrained to such a curve can also lead to ambiguities in projective camera estimation. This illustrates that degeneracy depends not only on the number of correspondences but also on the geometric constraints relating the points.

=== Factorisation of the Perspective Projection Matrix

The DLT estimate does not explicitly enforce the constraint that $R$ is an orthogonal rotation matrix:

$
R R^T = I
$

A valid rotation matrix must additionally satisfy:

$
det(R) = 1
$

The estimated projection matrix can subsequently be decomposed into intrinsic and extrinsic camera parameters, typically using *RQ decomposition* or an equivalent factorization.

Given a $3 times 4$ matrix $M$ of full rank, we want to decompose it as:

$
M = K [R | bold(t)]
$

Let:

$
M = [tilde(M) | bold(m)_4]
$

where $tilde(M)$ is the left $3 times 3$ block of $M$ and $bold(m)_4$ is its last column.

The matrix $tilde(M)$ can be factored into an upper triangular matrix $K$ and an orthogonal matrix $R$:

$
tilde(M) = K R
$

where $K$ is the intrinsic matrix and $R$ is the rotation matrix.

One way to obtain this factorization is to perform a QR decomposition of the inverse matrix:

$
tilde(M)^(-1) = Q U
$

where $Q$ is orthogonal and $U$ is upper triangular.

Since:

$
tilde(M)^(-1) = R^(-1) K^(-1) = R^T K^(-1)
$

we can identify:

$
R = Q^T
$

$
K = U^(-1)
$

However, the decomposition must also satisfy the rotation constraint $det(R)=1$. If $det(Q)=-1$, a sign correction is required.

Defining:

$
s = det(Q)
$

we obtain:

$
R = s Q^T
$

$
K = s U^(-1)
$

This sign correction preserves the factorization up to the arbitrary global scale of the projection matrix. The projection matrix can be multiplied by $-1$ without changing the image projections.

The intrinsic matrix $K$ can then be normalized according to the conventional camera calibration model, which requires positive diagonal elements, zero skew when assumed by the model, and $K_(3,3)=1$.

After choosing the appropriate signs and normalizing the intrinsic matrix, the translation vector can be recovered from:

$
bold(t) = K^(-1) bold(m)_4
$

If the projection matrix has been rescaled during the sign correction, the same scale must be applied consistently to its last column.

#note[
The estimated projection matrix $M$ is affected by measurement noise, so the recovered rotation matrix $R$ may not be exactly orthogonal and may need to be adjusted to the nearest valid rotation matrix.

To improve numerical conditioning, the 3D world points and 2D image points should be normalized before applying DLT.

If $T$ and $U$ are the image and world coordinate normalization transformations, respectively, and $M_n$ is the estimated projection matrix in normalized coordinates, the original projection matrix is recovered as:

$
M = T^(-1) M_n U
$
]

=== Re-projection error

The *re-projection error* measures how well the estimated camera parameters fit the observed data. It is defined as the Euclidean distance between an observed image point and the corresponding 3D point re-projected onto the image plane.

For the $i$-th correspondence, the error is:

$ e_i = norm(bold(p)^i - pi(M P^i)) $

where $bold(p)^i$ is the observed image point, $P^i$ is the corresponding homogeneous 3D world point, and $pi$ converts homogeneous image coordinates into Cartesian coordinates.

The overall calibration error can be evaluated using the sum of squared re-projection errors:

$ E = sum_(i=1)^n e_i^2 $

Alternatively, the root mean square error (RMSE) is defined as:

$ "RMSE" = sqrt((1/n) sum_(i=1)^n e_i^2) $

A smaller re-projection error indicates that the estimated camera model better fits the observed correspondences. Ideally, the error would be zero, although measurement noise and model inaccuracies generally prevent this in practice.

#figure(
  image("../images/1/re-projectioon.png", width: 50%),
)

#figure(
  image("../images/1/re-rprojection2.png", width: 35%),
  caption: [Re-projection error.]
)

=== Non-linear calibration refinement

The camera parameters estimated through DLT can be refined by minimizing the re-projection error using non-linear least squares.

Let $bold(p)_i$ denote the observed image coordinates and $P^W_i$ the corresponding 3D world points. The optimization problem can be written as:

$ (K, R, bold(t), bold(k)) = arg min_(K,R,bold(t),bold(k)) sum_(i=1)^n norm(bold(p)_i - pi(P_W^i, K, R, bold(t), bold(k)))^2 $

where $bold(k)$ contains the lens distortion parameters. In the simplest radial distortion model, $bold(k)$ may contain the coefficient $k_1$.

Unlike the initial linear DLT estimation, this refinement directly optimizes the camera parameters while accounting for lens distortion. The optimization can be performed using non-linear least-squares algorithms such as *Levenberg–Marquardt*.

#figure(
  grid(
    columns: 2,
    image("../images/1/re-rprojection2.png", width: 80%),
    image("../images/1/re-projection3.png", width: 80%),
    image("../images/1/re-projection4.png", width: 80%),
    image("../images/1/re-projection5.png", width: 80%),
  ),
  caption: [Camera calibration and re-projection illustrations.]
)

=== Calibrating Radial Distortion
Let us now see how to calibrate the radial distortion: the goal is to derive the coefficients $k_1 , k_2, dots, k_n$.  Suppose initially that we know the PPM with its parameters and the 3D coordinates of a number of control points, let M be one of them and let m = [u, v, 1]T be the corresponding ideal image point, according to the pinhole:
$ bold(m) tilde.eq P bold(M) $

Due to radial distortion the point $bold(hat(m)) = hat(u), hat(v), 1]^T$ observed in the image does not coincide with the ideal point bolde(m). Each point gives two linear
equations (in normalised image coordinates) in the unknown coefficients $k_1 , k_2 , dots k_n$.

Since there are usually more points than coefficients, we obtain an overdetermined system to be solved with least-squares.

The assumption that the PPM is known, however, is unrealistic, since the radial distortion must be estimated at the same time as the calibration, thus the
ideal points are not accessible. It is therefore necessary to proceed iteratively,alternating between resection and radial distortion estimation, by which the distorted
coordinates are corrected, until convergence is achieved.

#note[In the iterative step we use the inverse model of radial distortion to correct the observed coordinates given the current estimate of the radial distortion coefficients
(thus approximating the ideal undistorted coordinates)]

=== Zhang's algorithm, 2000: calibration from planar patterns

In calibration by resection, one needs a non-planar object on which the coordinates of the control points have to be measured with great accuracy. In practice, such an object is difficult to construct.

Tsai and Huang's DLT method requires 3D points with known coordinates and a suitable non-degenerate 3D configuration. A set of coplanar points alone is insufficient to estimate a general 3D projection matrix uniquely.

Zhang's algorithm, on the other hand, allows camera calibration using a *planar calibration pattern*, such as a checkerboard. The pattern is easier to create and manipulate because its points have known coordinates in a single plane.

#definition[Planar grid][A planar grid is a flat, two-dimensional surface with a regular arrangement of known points or features, often used as a calibration target in computer vision and camera calibration.]

The algorithm uses multiple views of the same planar grid. Although the grid remains planar, its apparent projection changes as the camera or the pattern moves, providing different constraints on the camera's intrinsic parameters.

#figure(
  image("../images/1/zhang.png", width: 80%)
)

#figure(
  image("../images/1/zhang2.png", width: 37%),
  caption: [Zhang's algorithm for camera calibration.]
)

==== Planar projection model

As in DLT, we begin with the perspective projection equation, neglecting lens distortion during the initial estimation.

We begin by establishing that the mapping between a plane $Pi$ in object space and its perspective image is a *homography*.

#definition[Homography][A homography is a projective transformation that maps points from one plane to another, preserving straight lines. It can be represented by a non-singular $3 times 3$ matrix and is defined up to scale.]
 This can be verified by choosing the world coordinate system so that the plane $Pi$ has equation $Z_w = 0$.

#figure(
  image("../images/1/Z_map.png", width: 45%),
  caption: [Mapping a planar surface to its perspective image through a homography.]
)

In Zhang's algorithm, all calibration points lie on the same plane, so their world coordinates satisfy:

$
Z_w = 0
$

The homogeneous coordinates of a point on the grid are therefore:

$
P = (X_w, Y_w, 0, 1)^T
$

Substituting these coordinates into the perspective projection equation gives:

$
lambda mat(delim: "[", u; v; 1) =
K
mat(delim: "[", bold(r)_1, bold(r)_2, bold(t))
mat(delim: "[", X_w; Y_w; 1)
$

Since $Z_w = 0$, the third column of the rotation matrix is multiplied by zero and disappears from the equation.

We can therefore define a new $3 times 3$ matrix $H$, called the *homography matrix*, as:

$
H = K [bold(r)_1, bold(r)_2, bold(t)]
$

where $bold(r)_1$ and $bold(r)_2$ are the first two columns of the rotation matrix, and $bold(t)$ is the translation vector.

The homography is explicitly represented as:

$
H = mat(
h_11, h_12, h_13;
h_21, h_22, h_23;
h_31, h_32, h_33
)
$

It is a non-singular matrix defined up to an arbitrary nonzero scale factor. Consequently, the mapping from the calibration plane to the image can be expressed as:

$
lambda mat(delim: "[", u; v; 1) =
H mat(delim: "[", X_w; Y_w; 1)
$

or, in compact form:

$
lambda bold(m) = H bold(P)
$

where $bold(P) = (X_w, Y_w, 1)^T$ denotes a point on the calibration plane.

The important observation is that *each view of the planar pattern provides a different homography*, while the intrinsic matrix $K$ remains constant for the same camera.

==== Estimating the homography

Let $bold(P)_i = (X_i^w, Y_i^w, 1)^T$ denote the homogeneous coordinates of the $i$-th planar point, and let $h_1^T$, $h_2^T$ and $h_3^T$ denote the rows of $H$.

The image coordinates satisfy:

$
u_i = (h_1^T bold(P)_i)/(h_3^T bold(P)_i)
$

$
v_i = (h_2^T bold(P)_i)/(h_3^T bold(P)_i)
$

Rearranging these equations eliminates the unknown scale and gives two homogeneous linear constraints:

$
(h_1^T - u_i h_3^T) bold(P)_i = 0
$

$
(h_2^T - v_i h_3^T) bold(P)_i = 0
$

These equations can be rewritten as:

$
mat(
bold(P)_i^T, 0^T, -u_i bold(P)_i^T;
0^T, bold(P)_i^T, -v_i bold(P)_i^T
)
mat(delim: "[", h_1; h_2; h_3)
=
mat(delim: "[", 0; 0)
$

For $n$ point correspondences from a single view, the individual systems can be stacked into a single homogeneous linear system:

$
Q_H h = 0
$

where:

$
Q_H = mat(
bold(P)_1^T, 0^T, -u_1 bold(P)_1^T;
0^T, bold(P)_1^T, -v_1 bold(P)_1^T;
dots.v, dots.v, dots.v;
bold(P)_n^T, 0^T, -u_n bold(P)_n^T;
0^T, bold(P)_n^T, -v_n bold(P)_n^T
)
$

and:

$
h = (h_1^T, h_2^T, h_3^T)^T
$

The resulting system can be written compactly as:

$
Q_H h = 0
$

==== Minimal solution

The homography matrix $H$ contains nine coefficients but is defined up to scale, giving eight independent degrees of freedom.

Therefore, the coefficient matrix $Q_H$, of size $2n times 9$, must have rank 8 to provide a unique non-trivial solution up to scale.

Each point correspondence provides two independent equations. Consequently, at least *four non-collinear points* are required to estimate a homography, provided that the configuration is non-degenerate.

==== Solution for n >= 4 points

For four or more correspondences, the homography can be estimated using *Singular Value Decomposition (SVD)*, following the same principle as the DLT solution for the general projection matrix.

The solution is the right singular vector of $Q_H$ associated with its smallest singular value. Reshaping this vector into a $3 times 3$ matrix gives the estimated homography $H$.

As with general DLT, coordinate normalization is recommended to improve numerical conditioning.

==== Recovering the intrinsic and extrinsic parameters from H

Once the homography has been estimated for each view, it can be decomposed into the intrinsic matrix and the first two columns of the rotation matrix, together with the translation vector:

$
H_j = K [bold(r)_1^j, bold(r)_2^j, bold(t)^j]
$

The intrinsic matrix $K$ is shared by all views of the same camera, while each view $j$ has different extrinsic parameters.

Since the columns of a rotation matrix are orthonormal, they satisfy:

$
(bold(r)_1^j)^T bold(r)_2^j = 0
$

$
norm(bold(r)_1^j) = norm(bold(r)_2^j) = 1
$

These constraints allow the intrinsic parameters to be estimated from multiple homographies.

The key idea is that each view contributes two independent constraints on the same intrinsic matrix $K$. By combining multiple views, we can recover the camera's intrinsic parameters without requiring any known 3D points outside the calibration plane.

==== Estimating the intrinsic parameters

The intrinsic matrix $K$ can be estimated by exploiting the geometric properties of a rotation matrix.

Define the symmetric matrix:

$
B := K^(-T) K^(-1)
$

Since $K$ is invertible, $B$ is symmetric positive definite.

Let $bold(h)_1^j$, $bold(h)_2^j$ and $bold(h)_3^j$ denote the columns of the homography $H_j$.

From:

$
H_j = K [bold(r)_1^j, bold(r)_2^j, bold(t)^j]
$

we obtain:

$
bold(r)_1^j = K^(-1) bold(h)_1^j
$

$
bold(r)_2^j = K^(-1) bold(h)_2^j
$

Substituting the expressions of the rotation columns into the orthogonality constraint gives:

$
(K^(-1) bold(h)_1^j)^T
(K^(-1) bold(h)_2^j) = 0
$

Using the transpose property $(A B)^T = B^T A^T$, we obtain:

$
(bold(h)_1^j)^T (K^(-1))^T K^(-1)
bold(h)_2^j = 0
$

For convenience, define the symmetric matrix:

$
B := K^(-T) K^(-1)
$

Thus, the orthogonality constraint becomes:

$
(bold(h)_1^j)^T B bold(h)_2^j = 0
$

The same substitution applied to the equal-norm constraint yields:

$
(bold(h)_1^j)^T B bold(h)_1^j -
(bold(h)_2^j)^T B bold(h)_2^j = 0
$

*Construction of the linear system*

Since $B$ is symmetric, it can be represented using six independent coefficients:

$
B = mat(
B_11, B_12, B_13;
B_12, B_22, B_23;
B_13, B_23, B_33
)
$

We collect these unknowns into the vector:

$
bold(b) =
(B_11, B_12, B_22, B_13, B_23, B_33)^T
$

To obtain linear equations in these unknowns, we expand the first constraint:

$
(bold(h)_1^j)^T B bold(h)_2^j =
B_11 h_11^j h_12^j
+ B_12(h_11^j h_22^j + h_21^j h_12^j)
$

$
+ B_22 h_21^j h_22^j
+ B_13(h_31^j h_12^j + h_11^j h_32^j)
$

$
+ B_23(h_31^j h_22^j + h_21^j h_32^j)
+ B_33 h_31^j h_32^j
$

This expression is linear in the six independent entries of $B$.

For convenience, define the six-dimensional vector:

$
v_(i j) =
(
h_(1i)^j h_(1j)^j,
h_(1i)^j h_(2j)^j + h_(2i)^j h_(1j)^j,
h_(2i)^j h_(2j)^j,
h_(3i)^j h_(1j)^j + h_(1i)^j h_(3j)^j,
h_(3i)^j h_(2j)^j + h_(2i)^j h_(3j)^j,
h_(3i)^j h_(3j)^j
)^T
$

where $h_i^j$ denotes the $i$-th column of the homography, with its components written as $h_(1i)^j$, $h_(2i)^j$, and $h_(3i)^j$.

The two constraints from each view can then be expressed as:

$
v_(12)^T bold(b) = 0
$

$
(v_(11) - v_(22))^T bold(b) = 0
$

Collecting the constraints from $N$ views gives the homogeneous linear system:

$
V bold(b) = 0
$

where $V$ is a $2N times 6$ matrix:

$
V = mat(
v_(12)^T;
(v_(11)-v_(22))^T;
dots.v;
v_(12)^T;
(v_(11)-v_(22))^T
)
$

The system is solved using SVD, selecting the right singular vector associated with the smallest singular value. This provides the estimate of the six independent coefficients of $B$, up to scale.

*Recovering K from B*

Once $B$ has been estimated, the intrinsic matrix $K$ can be recovered through matrix factorization.

Since:

$
B = K^(-T) K^(-1)
$

we can use Cholesky decomposition to obtain:

$
B = L L^T
$

where $L$ is lower triangular.

Comparing the two expressions gives:

$
L = K^(-T)
$

and therefore:

$
K = L^(-T)
$

The resulting intrinsic matrix is then normalized to satisfy the conventional camera calibration model, including $K_(3,3)=1$ and the appropriate sign conventions.

The Cholesky decomposition requires $B$ to be positive definite. In the presence of measurement noise, the estimated matrix may not satisfy this condition, in which case an appropriate positive-definite correction is necessary.

==== Recovering the extrinsic parameters

Once the intrinsic matrix $K$ is known, the extrinsic parameters can be recovered independently for each view.

Starting from the homography:

$
H_j = K [bold(r)_1^j, bold(r)_2^j, bold(t)^j]
$

we can directly compute:

$
K^(-1)H_j =
[bold(r)_1^j, bold(r)_2^j, bold(t)^j]
$

However, since the homography is defined up to an arbitrary scale, the recovered vectors must be rescaled to satisfy the rotation constraints.

*Scale normalization*

The first two columns of a rotation matrix must have unit norm. Therefore, we estimate the scale factor as:

$
lambda_j = 1 / norm(K^(-1) bold(h)_1^j)
$

The extrinsic parameters are then obtained as:

$
bold(r)_1^j = lambda_j K^(-1) bold(h)_1^j
$

$
bold(r)_2^j = lambda_j K^(-1) bold(h)_2^j
$

$
bold(t)^j = lambda_j K^(-1) bold(h)_3^j
$

*Recovering the rotation matrix*

The third rotation column is computed using the cross product of the first two columns:

$
bold(r)_3^j = bold(r)_1^j times bold(r)_2^j
$

The rotation matrix is assembled as:

$
R_j = [bold(r)_1^j, bold(r)_2^j, bold(r)_3^j]
$

Since the homography is defined up to scale, the sign of the scale factor must be chosen so that the calibration points lie in front of the camera.

*Rotation refinement*

Due to measurement noise, the estimated rotation matrix may not be perfectly orthogonal. It can be corrected using SVD, projecting it onto the nearest valid rotation matrix and enforcing:

$
R_j^T R_j = I, quad det(R_j)=1
$

==== Minimum number of views and practical calibration

The matrix $B$ is symmetric and contains six independent coefficients. However, since the system $V bold(b)=0$ is homogeneous, its solution is defined up to scale. Consequently, it has five independent degrees of freedom.

Each calibration view provides two independent constraints on $B$. Therefore, the minimum number of views must satisfy:

$
2N >= 5
$

and hence:

$
N >= ceil(5/2) = 3
$

Thus, *at least three suitably independent views* are generally required to estimate all five intrinsic degrees of freedom without additional assumptions.

However, this is only a theoretical minimum. The views must have sufficiently different orientations to provide independent constraints. Repeated or very similar views may lead to a poorly conditioned system, even when their number is sufficient.

In practice, approximately 20–50 diverse, well-distributed views can improve calibration accuracy. The calibration pattern should cover different image regions and be observed with different tilts and orientations, rather than simply translated while remaining parallel to the image plane.

Finally, lens distortion is estimated separately using the observed point correspondences and the recovered camera parameters, typically through nonlinear optimization that minimizes the reprojection error.

=== Calibration procedure

The complete calibration procedure can be summarized as follows:

+ Detect the known planar calibration points in each image.
+ Estimate the homography $H_j$ for each view using DLT.
+ Determine the intrinsic matrix $K$ by combining the linear constraints from all homographies.
+ Recover the extrinsic parameters $R_j$ and $bold(t)_j$ for each view.
+ Refine the intrinsic parameters, extrinsic parameters and lens distortion coefficients by minimizing the non-linear re-projection error.

Each view has its own homography and extrinsic parameters, but all views share the same intrinsic matrix $K$. Using multiple views with diverse orientations and positions provides stronger constraints and generally improves calibration accuracy.

#figure(
  image("../images/1/type_of_t.png", width: 70%),
  caption: [Type of 2D transformations.]
)

=== Projective transformations

In projective geometry and computer vision, a homography is a transformation that maps the points of one plane to another plane. It is commonly used to describe the geometric relationship between two different perspectives of the same planar scene.

- A point $(x, y)$ is transformed into $(x', y')$ via:

$
  x' = (a_1 x + a_2 y + a_3) / (a_7 x + a_8 y + 1)
$
$
  y' = (a_4 x + a_5 y + a_6) / (a_7 x + a_8 y + 1)
$

- Homogeneous coordinates:

$
  lambda
  vec(x', y', 1)
  =
  mat(
    a_1, a_2, a_3;
    a_4, a_5, a_6;
    a_7, a_8, 1
  )
  vec(x, y, 1)
$

#figure(
  image("../images/1/projecttive.png", width: 30%),
  caption: [Example of projective transformation.]
)

== Camera localization

This is the problem of determining the 6 DoF pose of a camera with respect to the world frame from a set of 3D-2D point correspondences.

It assumes that the camera is already calibrated, by mean we know the intrinsic parameters $K$ and the distortion coefficients $bold(k)$.

The DLT can be used to solve this problem, but is suboptimal.

=== Solutions to the camera localization problem

We want to study algebraic solutions to the problem:
#figure(
  image("../images/1/c_local.png", width: 70%),
  caption: [Camera localization problem.]
)

How many point are needed to solve the problem? 
- 1 Point: infinite solutions

  #figure(
    image("../images/1/point1.png", width: 75%),
    caption: [1 point: infinite solutions.]
  )
- 2 Points: infinitly many solutions, but these are bounded

  #figure(
    image("../images/1/point2.png", width: 75%),
    caption: [1 point: infinite solutions.]
  )
- 3 Points: finite number of solutions, but can be up to 4

  #figure(
    image("../images/1/point3.png", width: 75%),
    caption: [1 point: infinite solutions.]
  )

  The Perspective-3-Point (P3P) problem is a fundamental technique in computer vision used to determine the pose (position and orientation) of a camera in space from three known 3D points and their 2D projections in the image. While classic methods calculate distances first, modern approaches directly optimize the pose.

  A more *modern version of P3P* was developed by Kneip in 2011 and *directly solves for the camera's pose* (not distances from the points):

  + Eliminate the camera's position and the features' distances to yield a system of 3 equations in _the camera's orientation alone._
  + Successively eliminate two of the unknown 3-DOFs (angles) algebraically and arrive at a *quartic polynomial equation.*

  Outperforms previous methods in terms of speed, accuracy, and robustness to close-to-singular cases.

- 4 Points: unique solution, if the points are in general position (not coplanar).

  En efficient algbraic solution to the PnP problems when $n>= 4$ was developed by Lepetit et al. in 2009, and is called EPnP (Efficient Perspective-n-Point):
  - EPnP expresses the n world's point as a weighted sum of four virtual control points, which are expressed in the camera frame as a function of the unknown pose. The problem is then solved by minimizing the reprojection error.
  - The coordinates of these virtual control points become the unknowns of the problem, which can be solved in O(n) time by solving a constants number of quartic plynomial points.
  - The final pose of the camera is then solved from control points.
  - All the PnP problems(solved by DLT, EPnP or P3P algorithms) are naturally prone to errors if there are outliers in the set of 3D-2D point correspondences. 
  - Therefore, it is common to use a robust estimation method such as RANSAC to identify and exclude outliers before solving for the camera pose.
  - RANSAC can be used in conjunction with any of the PnP algorithms, to remove the outliers.

=== Random Sample Consensus (RANSAC)

RANSAC (Random Sample Consensus) is an iterative, non-deterministic algorithm used to estimate model parameters from data containing inliers (consistent with the model, possibly affected by noise) and outliers (inconsistent data). It repeatedly selects random subsets of observations to estimate the model and identifies the inliers that best fit it. By reducing the influence of outliers, RANSAC provides robust estimates, with the probability of finding a good solution increasing with the number of iterations.

  #figure(
    image("../images/1/RANSAC.png", width: 60%)
    )

RANSAC iteratively estimates a model from data containing both inliers and outliers by repeating the following steps:
+ Randomly select a minimal subset of data points and estimate a candidate model.
+ Evaluate all data points against the model, classifying those within an error threshold as inliers and the others as outliers.
+ Evaluate the consensus set, consisting of all inliers, and retain the model if it fits a sufficient number of points.
+ Optionally refine the model by re-estimating its parameters using all the inliers.
The process is repeated for a fixed number of iterations, aiming to find the model that best fits the largest consensus set, using least squares estimation or other optimization techniques.

#figure(
    image("../images/1/RANSAC2.png", width: 60%)
    )