#import "@preview/scholia:0.1.0": *

= Introduction to Perspective and Sampling Theorem

An imaging device works by collecting light reflected from objects in the scene and  creating a two-dimensional image. 

If we want to use the image to gain information about the scene, we need to be familiar with the nature of this process that we would like to be able to reverse.

#note("The word “camera” is the Latin word for “chamber”. It was originally used in  reference to the camera obscura (dark chamber), a dark, enclosed room used by artists and scientists in the sixteenth century to observe the projected image of an external object through a small hole. Over time, the term was adapted to refer to the devices used to capture and record images, such as cameras")

== Perspective Projection

The simplest geometric model of image formation is the pinhole camera, represented in the figure below:

#figure(
image("../images/pinhole_camera.png", width: 60%),
caption: [Schema of a pinhole camera.]
)

#note("It is based on the principle of the camera obscura. A tiny hole in one wall of a dark room allows light rays to enter and form an image of theoutside world on the opposite wall, called the image plane.")

Every point in the scene emits or reflects light. The amount of light
depends on the properties of the material and on the illumination of the
scene.

Light rays from different points travel towards the pinhole. Since the
hole is extremely small, only a single ray, or a very small number of
rays, from each point can pass through it and reach the image plane.

The resulting image is inverted with respect to the scene because rays
from the upper part reach the lower part of the image plane, and vice
versa.

#definition[Pinhole Camera Model][

  Let $M$ be a point in the scene with coordinates $(X, Y, Z)$, and let

  $M'$ be its projection onto the image plane through the pinhole $C$,

  with coordinates $(X', Y', Z')$. If $f$ is the distance between $C$

  and the image plane (focal length), from the similarity of the

  triangles we obtain:

  $ (-X') / f = X / Z quad (-Y') / f = Y / Z $

  Therefore:

  $ X' = (-f X) / Z quad Y' = (-f Y) / Z quad Z' = -f $
]

These equations define the perspective projection. The minus signs
indicate that the image is inverted with respect to the scene.

The focal length $f$ determines the magnification: increasing $f$
increases the image size. Since the image plane has a fixed working area,
moving it farther from the pinhole also reduces the field of view, i.e.,
the portion of the scene visible in the image.

The division by $Z$ causes the foreshortening effect: objects appear
smaller as their distance from the observer increases. For example,
railway sleepers with the same actual length appear progressively shorter
in the image.

The geometry of image formation allows us to start from a point on the image plane and trace a line through the pinhole into the scene, finding the corresponding point in 3D space. This process is called *back-projection*.

In computer vision, the camera is more than a flat image sensor. The imaging sensor captures the projection of the scene onto the image plane, while the camera system processes this data to extract relevant information about the scene, such as the position and distance of objects.

By combining the imaging sensor, the processing software, and the projection model, we can reconstruct the lines that pass from points on the image plane through the pinhole and into the scene. This allows us to infer spatial information from the 2D image.

Therefore, computer vision uses the image plane not only to represent the scene, but also as a starting point for recovering information about its 3D structure.

If the sensor measures only lines, why does the position of the image plane matter if we obtain the same lines? The answer is that the image plane is crucial for determining the scale of the scene.

The physical dimensions represented on the image plane are not always known exactly. The distance between the pinhole and the image plane, i.e. the focal length, determines the scale of the projection: it affects both the portion of the scene captured by the camera and the apparent size of objects in the image.

We measure it using an adimentional quantity called pixel.

If we need to obtain the same line independently of the position of the image plane, wer need everything to scale proportionally in the image plane, and in the orthogonal image plane called optical axis, optical axis of the projection model, not about the lenses.

#figure(
image("../images/optical_axis.png", width: 60%),
caption: [Schema of the optical axis.]
)

=== Perspective Projection Equations

Consider a point $P$ in the scene, as shown in the figure below:

#figure(
image("../images/projection.png", width: 70%),
caption: [Schema of the perspective projection of a point $P$ onto the image plane.]
)

A ray from the scene point $P$ passes through the point $O$, which is the origin of the camera coordinate system, and intersects the image plane at a point $p$. This point $p$ is the *perspective projection* of $P$ onto the image plane.

#note("The line passing through the center of projection $O$ and the center of the image plane, in a direction perpendicular to the image plane, is called the optical axis of the camera. The optical axis is perpendicular to the image plane and passes through the center of projection $O$.")

The coordinates of $P$ are $(X, Y, Z)$, while the coordinates of its projection $p$ are $(x_c, y_c, z_c)$. The distance between the center of projection $O$ and the image plane is $f$, which is called the *focal length* of the camera.

The points $P$, $O$, and $p$ lie on the same line. In general, this line is not perpendicular to the image plane: only a ray passing through the optical axis intersects the image plane orthogonally.

We define the $x$- and $y$-axes as the horizontal and vertical axes of the image plane, respectively. The $z$-axis is the optical axis of the camera, and the origin $O$ of the camera coordinate system is located at the center of projection.

With this convention, the image plane is located at a distance $f$ from $O$ along the negative $z$-axis. Its center, denoted by $c$, lies on the optical axis.

Using the geometry of similar triangles, we can calculate the coordinates of the projected point $p$ as a function of the coordinates of $P$ and the focal length $f$.

Using the coordinate system shown in the figure below, the scene point $P$ has coordinates $(X, Y, Z)$, while its projection $p$ on the image plane has coordinates $(x_c, y_c, z_c)$:

#figure(
image("../images/projection2.png", width: 70%),
caption: [Geometric construction used to derive the perspective projection equations.]
)

Since $p$ lies on the image plane, its $z$-coordinate is

$ z_c = -f. $

By considering the similar triangles, we obtain

$ (-z_c) / Z = (-x_c) / X = (-y_c) / Y. $

Since $-z_c = f$, this becomes

$ f / Z = (-x_c) / X = (-y_c) / Y. $

Therefore, the perspective projection equations are

$ cases(
x_c = -f X / Z,
y_c = -f Y / Z
) $

These equations show that the coordinates of the projected point depend on the coordinates of the original 3D point and on the focal length $f$. In particular, the division by $Z$ causes the apparent size of objects to decrease as their distance from the camera increases.

=== Weak Perspective Projection

In a weak perspective projection, the depth $Z$ is assumed to vary only slightly within the scene. Therefore, the division by $Z$ can be approximated by a constant average depth $Z_0$.

The coordinates of the projected point are then given by

$ cases(
x_c = -f X / Z_0,
y_c = -f Y / Z_0
) $

#figure(
image("../images/weak_perspective.png", width: 70%),
caption: [Weak perspective projection diagram.]
)

Under this approximation, all points in the scene are assumed to have approximately the same depth. Consequently, the perspective scaling factor $-f/Z$ can be considered approximately constant.

Weak perspective therefore preserves the main effect of perspective projection, namely the scaling of the scene with depth, while neglecting small variations in depth within the scene. It is a useful approximation when the depth variation is small compared with the average distance of the scene from the camera.

=== Orthographic Projection

In an orthographic projection, perspective effects are completely neglected. In particular, the depth-dependent scaling factor is not present, so the projected coordinates do not depend on $Z$.

With the coordinate convention used here, the projected coordinates are

$ cases(
x_c = X,
y_c = Y
) $

#figure(
image("../images/orthographic_projection.png", width: 70%),
caption: [Orthographic projection diagram.]
)

Therefore, points at different depths are projected onto the image plane with the same scale. Parallel lines in the scene remain parallel in the projection, and the apparent size of an object does not change with its distance from the camera.

== Digital Images

In a digital camera, the image plane contains a silicon image sensor, which can be based on either *CCD* (Charge-Coupled Device) or *CMOS* (Complementary Metal-Oxide-Semiconductor) technology.

The sensor consists of a large number of *photosensitive elements*, arranged in an $n times m$ array of small rectangular cells. Each cell detects the incident light and converts the absorbed light energy into an *electrical charge*. The amount of charge accumulated is related to the intensity of the incident light.

The electrical signals produced by the sensor are then read and converted into a digital image, represented as an $N times M$ matrix of integer values. For example, an 8-bit grayscale image uses values in the range $0$ to $255$, where each matrix element represents a *pixel* (picture element).

We denote by $I(u, v)$ the brightness value of the pixel located at column $u$ and row $v$. The sensor array and the digital image do not necessarily have the same dimensions. Consequently, each image pixel corresponds to a rectangular area on the sensor, called the *pixel footprint*, which does not necessarily coincide with a single sensor cell. The size of this footprint is called the *effective pixel size* and is typically on the order of $10^(-6)$ m.

=== CCD Readout

A *CCD* (Charge-Coupled Device) is a type of image sensor in which the electrical charges generated by the photosensitive elements are physically transferred through the sensor to a common output circuit.

The key idea behind a CCD is that the charge generated by each photosensitive element is not directly converted into a digital value at that element. Instead, the accumulated charges are progressively *shifted* from one storage element to the next until they reach the output amplifier.

This transfer is performed using *shift registers*. A shift register is a chain of storage elements that moves its stored charge by one position whenever a clock pulse is applied. In a CCD image sensor, these registers allow the charges to be transferred in a controlled sequence from the sensor array to the output.

For a typical CCD architecture, the readout proceeds in two stages. First, the charges corresponding to a row of pixels are transferred into the *vertical CCD registers*. Clock pulses then shift these charges downward through the vertical registers until they reach a *horizontal CCD register*. The horizontal register subsequently shifts the charges one position at a time toward the output amplifier.

#figure(
image("../images/CCD.png", width: 70%),
caption: [CCD readout process.]
)


The output amplifier converts the transferred charge into an electrical voltage. This analog signal is then sampled and converted into a digital value by an *analog-to-digital converter (ADC)*, producing the corresponding pixel value in the digital image.

#figure(
image("../images/CCD2.png", width: 60%),
caption: [CCD pipeline.]
)

The fundamental characteristic of a CCD is therefore the *sequential transfer of accumulated charge*: the sensor first converts light into charge, and the charge is then shifted through the CCD registers toward the output where it is measured and digitized.

The conversion from the continuous physical signal to a digital image involves two fundamental steps: *sampling*, which discretizes the spatial coordinates by associating measurements with discrete pixels, and *quantization*, which maps the measured signal amplitudes to a finite set of discrete intensity values.

Typically, 8-bit quantization is used, which allows for 256 discrete intensity levels. This means that the continuous range of light intensities is divided into 256 intervals, and each pixel value is assigned to the corresponding interval based on the measured brightness.

In this way, the continuous light distribution is transformed into a finite matrix of pixels, each containing a discrete numerical value representing the measured brightness.

=== Interline Transfer CCD

In an *interline transfer CCD*, each column of photosensitive elements is placed next to a *vertical CCD register*. At the end of the exposure, the charge accumulated by each pixel is rapidly transferred to the adjacent register. The image area can then start a new exposure while the previous frame is being shifted through the vertical registers to the horizontal register and finally to the output amplifier.

This allows *image acquisition and readout to occur almost simultaneously*, but the registers occupy part of the sensor area, reducing its photosensitive fraction.

=== Frame Transfer CCD

In a *frame transfer CCD*, the sensor is divided into an *image area* and a light-shielded *storage area*. At the end of the exposure, the entire frame is rapidly transferred from the image area to the storage area. The image area can then start a new exposure while the previous frame is read from the storage area through the vertical and horizontal registers.

This provides a large photosensitive area, but requires an additional storage area on the sensor.

#figure(
image("../images/CCD3.png", width: 60%),
caption: [CCD frame transfer.]
)

=== CMOS Image Sensor

A *CMOS* (Complementary Metal-Oxide-Semiconductor) image sensor is a type of digital image sensor in which each photosensitive pixel converts the incident light into an electrical signal and can be read *independently*.

#figure(
image("../images/CMOS.png", width: 60%),
caption: [CMOS image sensor.]
)

Unlike a CCD, where the accumulated charge is sequentially transferred through shift registers toward a common output amplifier, a CMOS sensor typically contains additional transistors within or near each pixel. These transistors allow the charge generated by a pixel to be converted into a voltage and addressed directly through the sensor's row and column circuitry.

The readout therefore works similarly to a matrix: the required row is selected and the pixels in that row are read through the column circuits. The resulting analog signals are then converted into digital values by an ADC.

The main advantage of CMOS sensors is that they allow *parallel and selective readout*, resulting in high readout speeds and low power consumption. They can also integrate additional processing circuitry directly on the sensor chip.

#note("Thus, the fundamental difference is that a CCD transfers charge through the sensor toward a common output, whereas a CMOS sensor reads pixels through individually addressable circuitry.
")

=== Explanation and Analysis of Sensor Structures

This diagram compares two main architectures for CMOS image sensors, focusing on the light path and sensitivity
#figure(
image("../images/fotodiodi.png", width: 80%),
caption: [Comparison of front-side and back-side illuminated CMOS image sensor architectures.]
)

- *Front-Side Illuminated (FSI)*
  - The diagram on the left shows a structure where the metal wiring layer is located above the photodiode layer.
  - Incidental light must pass through the metal wiring grid before being converted into a signal by the photodiodes.

  *Advantages:*
  - Mature and well-established design.
  - Simpler and more cost-effective manufacturing process.

  *Disadvantages:*
  - Light occlusion: A significant portion of photons is blocked or reflected by the metal wiring, reducing quantum efficiency.
  - Lower sensitivity in low-light conditions.
  - Higher tendency for vignetting (darkening of the corners).

*Back-Side Illuminated (BSI)*
  - The diagram on the right shows an inverted structure, where the photodiode layer is located above the metal wiring.
  - Light hits the photodiodes directly, unobstructed by wires, after passing through filters and lenses.

  *Advantages:*
  - Maximum sensitivity: Light has a direct path, maximizing quantum efficiency.
  - Exceptional performance in low-light conditions.
  - Less vignetting and a wider angle of incidence.

  *Disadvantages:*
  - Extremely complex manufacturing process (requires wafer thinning down to the micron level).
  - Higher production costs.
  - Higher risk of crosstalk between adjacent pixels.

== Thin Lenses

Lenses allow a larger opening than a pinhole, which increases the amount of light that can reach the image plane. This allows for shorter exposure times and better image quality.

This helps us intercept a larger amount of light and focus it onto the image plane, but it also introduces optical aberrations that can distort the image. Lenses are designed to minimize these aberrations and produce a sharp image.

A camera is just a camera obscura with a lens. The lens focuses light from the scene onto the image plane, allowing for a larger aperture and better image quality.

Remembering Snell's law:

#definition[Snell's Law][
  Snell's law describes how light rays change direction when they pass from one medium to another with a different refractive index. It states that the ratio of the sine of the angle of incidence to the sine of the angle of refraction is equal to the ratio of the refractive indices of the two media:

  $ n_1 sin(theta_1) = n_2 sin(theta_2) $

  where $n_1$ and $n_2$ are the refractive indices of the first and second media, respectively, and $theta_1$ and $theta_2$ are the angles of incidence and refraction, respectively.
]

The material that we use for the lens has more or less the same refractive index as the air, so the light rays are bent when they enter and exit the lens. The curvature of the lens surfaces determines how much the light rays are bent, and this allows us to focus the light onto the image plane.

Not all material responses the same way to light, so not all the materials are suitable for lenses. The refractive index of the lens material must be carefully chosen to minimize aberrations and produce a sharp image.

#figure(
image("../images/snell.png", width: 40%),
caption: [Optical refraction diagram.]
)

#definition[Focal Length][
  The *focal length* f of a lens is the distance from the lens to the point where parallel rays of light converge to a single point on the image plane. The focal length determines the magnification and field of view of the camera:
  $ f =  R / (2(n-1)) $

  where $R$ is the radius of curvature of the lens surfaces and $n$ is the refractive index of the lens material. A shorter focal length results in a wider field of view, while a longer focal length results in a narrower field of view and higher magnification.
]

All rays from the scene point that are intercepted by the lens are deviated into a point p in the image plane at a different location based on the angle of incidence and on the characteristics of the lens. 


== Sensor chip
The sensor chip is an integrated circuit connected to the external world through electronic components. It captures light and converts it into electrical signals.

From a modeling point of view, the hardware sensor provides measurements that can be represented as program variables, allowing software to process the captured information and perform calculations.

How do we obtain a digital image made of pixels from a camera's hardware sensor and software driver? To answer this question, we need to understand the concept of *sampling* and how it converts a continuous scene into a digital representation.

The overall process starts with the real-world scene, which is projected onto the image plane. The sensor samples the light distribution and converts it into a set of discrete measurements. These measurements are then represented in memory as a matrix of values and can be displayed as a digital image.

The sensor consists of an array of photosensitive elements that respond to the intensity of the incoming light. Each element produces a measurement that contributes to the digital representation of the image.

== Radiometry 

Radiometric image formation models describe how physical properties of
the scene, such as light and material characteristics, are represented
in a computational model.

An important part of this process is assigning spatial positions and
labels to points in the scene. These labels can be based on properties
such as color, texture, or other visual characteristics.

== Pinhole Camera Model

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

This limit is theoretical, and in practice, we often sample at a higher rate to account for imperfections in the sampling process and to ensure accurate reconstruction. This is due to the nature of real-world signals and of the reconstruction filters used in the sampling process, which do not have a ideal response and an infinite slope, so we do sample like from 3 to 5 times the Nyquist rate.

An *analog-to-digital converter (ADC)* is a hardware component used to convert a *continuous signal* into a *digital representation*. The ADC first *samples* the continuous signal at discrete time intervals. At each sampling instant, it measures the signal's *amplitude*, producing a sequence of samples that represents the original signal.

However, *sampling alone is not sufficient* to store the signal digitally. The amplitude values are continuous, so they must also be *quantized*.

The quantity $Delta y$, called the *amplitude of the least significant bit (LSB)*, represents the *smallest change in amplitude* that can be distinguished by the digital system. It determines the *resolution of the quantization process*, which maps continuous amplitude values to a finite set of *discrete levels*.

To perform *quantization*, the range of possible amplitude values is divided into a finite number of *intervals*, each corresponding to a specific *digital code*. The number of bits used for quantization determines the number of available *discrete levels*:

$ "levels" = 2^N $

where $N$ is the number of *bits* used in the quantization process.

For example, if *8 bits* are used, there are:

$ 2^8 = 256 $

*discrete levels*. This means that the continuous amplitude values are mapped to one of *256 possible digital levels*. Since the original amplitude is continuous while the digital representation is discrete, this *quantization process introduces an error* called *quantization error*, which affects the accuracy of the digital representation.

When we change the value of the *least significant bit (LSB)*, we change the *spacing between the discrete quantization levels*. A *smaller LSB value* results in *higher resolution*, allowing for a more precise representation of the original signal. Conversely, a *larger LSB value* reduces the resolution and increases the *quantization error*.

We cannot assume that images, whether *color or grayscale*, captured by a camera are perfect. The captured signal is affected by *noise* introduced by the camera's electronic components and by the environment. This noise is not necessarily negligible and should be considered as part of the *acquired signal*.

In particular, the noise entering the ADC can have an amplitude comparable to, or even larger than, the amplitude of the *LSB*. Therefore, the noise can significantly affect the resulting *digital representation* of the image.

A single complex signal can be represented as a combination of *sinusoidal signals*, each with a specific *frequency, amplitude, and phase*. The *Fourier transform* is a mathematical tool that allows us to analyze the *frequency content* of a signal by decomposing it into its constituent sinusoidal components.

Slower sinusoidal signals correspond to *lower frequencies*, while faster sinusoidal signals correspond to *higher frequencies*. The slower components generally contain more *energy*, while the faster components contain less energy. We are interested in the *lower-frequency components* because they are important for *image representation*. The higher-frequency components may be less important and can sometimes be *discarded*, depending on the *application* and its requirements.

#figure(
image("../images/frequency.png", width: 60%),
caption: [Schema of *frequency content*.]
)

#definition[Aliasing][
  *Aliasing* is a phenomenon that occurs when a signal is sampled at a rate lower than the Nyquist rate. It causes *different signals to become indistinguishable* when sampled, leading to *distortion* and *loss of information* in the reconstructed signal.
]

#figure(
image("../images/aliasing.png", width: 60%),
caption: [Schema of *aliasing*.]
)


When aliasing occurs, high-frequency components of the signal are *misrepresented* as lower-frequency components in the sampled data. This can result in *artifacts* and *visual distortions* in images, such as *moiré patterns* or *jagged edges*.