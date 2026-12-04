#import "@preview/scholia:0.1.0": *
#import "@preview/cetz:0.3.4"
= Bayesian Filtering
Robotics is the science of perceiving and manipulating the physical world through computer-controlled devices. Robots interact with their environment using sensors and actuators, but their operation is affected by several sources of uncertainty. These include unpredictable environments, sensor limitations and noise, inaccurate actuation, approximations in internal models, and computational constraints that require the use of approximate algorithms. While uncertainty can be minimized in structured environments, it becomes a major challenge in dynamic and unpredictable scenarios, such as autonomous driving or domestic robotics. Therefore, managing uncertainty is essential for developing robust and reliable robotic systems capable of operating in the real world.


== Probabilistic robotics

Probabilistic robotics is a relatively new approach to robotics that pays tribute to
the uncertainty in robot perception and action. 

The key idea in probabilistic robotics is to represent uncertainty explicitly using the calculus of probability, but instead of relying on a single *best guess* as to what
might be the case, probabilistic algorithms represent information by probability distributions over a whole space of guesses. By doing so, they can
represent ambiguity and degree of belief in a mathematically sound way.

Probabilistic algorithms degrade gracefully in the face of uncertainty. 

=== Global localization

#definition[Global localization][Global localization is the problem of determining a robot's position within a known environment when its initial location is completely unknown.]

Consider an environment with three indistinguishable doors. Initially, the robot has no information about its position, so its belief is represented by a *uniform probability distribution* over all possible locations.

#definition[Belief][The belief represents the robot's knowledge about its current state as a probability distribution over all possible states. It explicitly accounts for uncertainty instead of assuming a single, perfectly known position.]

As the robot acquires sensor measurements and moves through the environment, its belief is progressively updated. This process can be described through the following steps:

- *Initial belief:* All locations are considered equally probable, since the robot has no prior information about its position.
- *First observation:* The robot detects that it is next to a door. The probability increases near locations corresponding to doors, producing three distinct peaks. Each peak represents a possible hypothesis about the robot's position. Since the doors are indistinguishable, all three hypotheses are equally plausible.
- *Robot motion:* The robot moves along the corridor. Its belief distribution shifts in the direction of motion, but also becomes wider due to the uncertainty introduced by the movement. In fact, the robot cannot determine its exact displacement because of errors in its motion model.
- *Second observation:* The robot detects another door. By combining this new measurement with its previous belief, the algorithm can eliminate or reduce the probability of inconsistent hypotheses. Most of the probability mass is now concentrated around one of the possible locations, allowing the robot to become much more confident about its position.
- *Further motion:* The robot continues moving through the environment, updating its belief whenever new sensor measurements become available.

#note[The probability distribution should not assign zero probability to unlikely locations. This accounts for the possibility of incorrect sensor measurements and prevents the robot from completely discarding hypotheses that might later turn out to be correct. Maintaining alternative hypotheses is essential for achieving robustness in uncertain environments.]

The probabilistic localization problem is therefore a *state estimation problem*. The robot does not maintain a single position estimate, but rather a probability density function (belief) over all possible locations. This representation allows the robot to explicitly account for uncertainty in both perception and motion.

#figure(
  image("../images/3/localization_markov.png", width: 60%),
  caption: [The basic idea of Markov localization: a mobile robot during global localization.]
)

#definition[Bayes filter][The Bayes filter is a probabilistic algorithm that recursively estimates the robot's state by combining information from its motion model and sensor measurements.]

The Bayes filter performs two main operations:

- *Prediction:* The previous belief is propagated according to the robot's motion model. Since motion is uncertain, the resulting distribution becomes more spread out, representing the possible positions the robot might have reached.
- *Correction:* A new sensor measurement is incorporated into the predicted belief. Locations that are more consistent with the observation receive higher probability, while inconsistent locations receive lower probability.

#note[Prediction accounts for information lost due to uncertain motion, whereas correction incorporates new information obtained through sensing. Their repeated application allows the robot to continuously refine its localization estimate.]

The combination of these two operations allows the robot to continuously estimate its position while accounting for the uncertainty introduced by the physical world.

=== Coastal navigation

Probabilistic reasoning is not limited to localization: it can also influence robot planning and control. In particular, a robot can anticipate how uncertainty will evolve along different trajectories and use this information when deciding which path to follow.

#definition[Coastal navigation][Coastal navigation is a probabilistic planning strategy in which a robot deliberately chooses trajectories that exploit environmental features to reduce localization uncertainty.]

The robot therefore considers not only the distance to the destination, but also the availability of environmental features that can provide useful information about its position.

#figure(
  image("../images/3/robot_navigation.png", width: 55%),
  caption: [Top: a robot navigating through open, featureless space may lose track of its position. Bottom: this can be avoided by staying near known obstacles.]
)

Consider two possible trajectories for reaching the same destination:

- *Path A -- Open space:* The robot moves through a relatively open environment, deprived of distinctive features that could help it localize itself. As it moves, uncertainty accumulates due to errors in the motion model. Consequently, the estimated trajectory progressively diverges from the actual one, making the robot increasingly uncertain about its position.
- *Path B -- Wall following:* Instead of crossing the open space, the robot moves towards a distinctive corner and then follows the wall. The presence of recognizable environmental features provides additional information that can be exploited through sensor measurements. This allows the robot to correct its position estimate and reduce the uncertainty accumulated during motion.

#note[Although the second trajectory may be longer, it offers a higher probability of successfully reaching the destination. The reason is that the robot is more likely to actually be at the estimated goal location when its localization uncertainty is taken into account.]

This example illustrates how the anticipation of uncertainty can influence the choice of control actions. The robot does not simply select the shortest trajectory, but considers how much uncertainty each possible path will introduce and how this uncertainty will affect the final result.

#definition[Active information gathering][Active information gathering is the process of deliberately selecting actions that acquire useful information about the environment or the robot's state, with the purpose of reducing uncertainty.]

In this case, the second trajectory is an example of active information gathering. The robot deliberately chooses actions that provide useful information about its environment, even when those actions do not directly minimize the distance to the target. Approaching walls and distinctive corners allows the robot to obtain additional sensor measurements and improve its localization.

More generally, *probabilistic planning* anticipates the uncertainty associated with future trajectories and can explicitly plan actions aimed at gathering information. *Probabilistic control* then translates these plans into actual robot movements.

#note[Considering uncertainty allows a robot to make more reliable decisions. The best trajectory is not necessarily the shortest one, but the one that provides the highest probability of successfully achieving the desired goal.]

=== Advantages and limitations of probabilistic robotics

Probabilistic robotics provides a unified framework that combines mathematical models with sensor measurements, overcoming the limitations of relying exclusively on either source of information. These principles extend across all levels of robotic software, from perception and state estimation to planning, control and learning.

Compared with traditional techniques, such as model-based motion planning and reactive behavior-based approaches, probabilistic methods are more robust when dealing with imperfect sensors and inaccurate models. This makes them particularly suitable for complex real-world environments, where uncertainty is unavoidable.

#definition[Probabilistic robotics][A paradigm in robotics that explicitly represents and reasons about uncertainty by combining probabilistic models with sensor measurements to estimate the robot's state and make decisions.]

Probabilistic algorithms provide practical solutions to several challenging robotic problems, including:

- *Localization:* Estimating the robot's position despite uncertainty in motion and perception.
- *Mapping:* Building accurate representations of large environments from noisy sensor measurements.
- *Robot learning:* Estimating environmental and system properties through repeated observations and interactions.

Unlike traditional model-based approaches, probabilistic methods do not require extremely accurate models of the robot or highly precise sensors. Instead, they combine information over time, reducing the sensitivity to individual measurement errors and model inaccuracies.

#note[Robot learning can be interpreted as a long-term estimation problem, in which the robot continuously updates its knowledge through observations and interactions.]

Despite these advantages, probabilistic robotics introduces two main limitations: *computational complexity* and the *need for approximation*.

#definition[Computational complexity][Probabilistic algorithms generally require more computational resources because they operate on entire probability distributions rather than maintaining a single state estimate.]

Computing exact posterior distributions is often intractable, particularly in continuous and high-dimensional state spaces. Therefore, approximations are required to make probabilistic inference computationally feasible.

For example, uncertainty can sometimes be represented using compact parametric models, such as Gaussian distributions, described by their mean and covariance matrix. However, these models may be insufficient for complex or multimodal distributions, requiring more sophisticated representations.

#note[Choosing a probabilistic representation involves a trade-off between computational efficiency and accuracy: simpler models are faster but may fail to capture complex uncertainty.]

Recent developments in computer hardware and more efficient probabilistic algorithms have significantly improved the practical applicability of these techniques. Nevertheless, computational challenges remain an important aspect of probabilistic robotics and must be considered when selecting an appropriate solution for a given problem.

=== State estimation

At the core of probabilistic robotics is *state estimation*, which consists of inferring quantities that cannot be directly observed from sensor measurements.

Robots rely on sensors to estimate variables such as their position and the location of nearby obstacles. However, sensor measurements provide only partial information and are affected by noise.

#definition[State estimation][The process of inferring unobservable state variables from noisy and incomplete sensor measurements.]

Probabilistic algorithms represent the robot's knowledge through *belief distributions* over possible world states, explicitly accounting for uncertainty.

#note[Robot localization is a typical example: the robot combines motion information and sensor measurements to estimate its position.]

== Robot Environment Interaction

In robotics, entropy is used in *information gathering* to quantify the uncertainty associated with the robot's knowledge of its environment and the information it may gain by executing specific actions and collecting new sensor measurements.

A robot interacts with its environment through two main mechanisms:

#figure(
  image("../images/3/robot.png", width: 80%),
  caption: [Robot–environment interaction.],
)

- *Sensing:* the robot acquires information about its environment through its sensors. However, measurements are affected by noise, and many aspects of the environment cannot be observed directly. Consequently, the robot cannot know the actual environment state with certainty and must maintain an internal *belief* about it.

- *Actuation:* the robot influences its environment through its actuators by executing control actions. However, the effects of these actions are often unpredictable, introducing uncertainty into the resulting environment state.

The environment, or world, can therefore be viewed as a dynamical system characterized by an internal state that evolves over time. Through sensing, the robot gathers information about this state, while through actuation, it influences its evolution.

As a consequence, each control action affects both the actual environment state and the robot's internal belief about that state. This continuous interaction between sensing and actuation forms the basis of *probabilistic state estimation*.

=== State

Environments are characterized by a *state*, denoted by $x$, which represents all aspects of the robot and its environment that can influence the future. The state at time $t$ is denoted by $x_t$.

Some state variables change over time, while others tend to remain constant. This distinction leads to two categories:

- *Dynamic state:* variables that change over time, such as the positions and velocities of people or other moving objects.
- *Static state:* variables that generally remain unchanged, such as the location of walls in a building.

The state also includes variables describing the robot itself, such as its pose, velocity and the operating conditions of its sensors.

Typical state variables include:

- *Robot pose:* describes the robot's position and orientation relative to a global coordinate frame. A rigid mobile robot moving in three-dimensional space has six pose variables: three Cartesian coordinates describing its position and three angular coordinates describing its orientation (pitch, roll and yaw). For robots operating in planar environments, the pose is usually represented by three variables: two position coordinates and the heading direction (yaw).

- *Robot configuration:* in robotic manipulation, the state includes the configuration of the robot's actuators. For example, a robotic arm may be described by the joint angles of its revolute joints. Each degree of freedom contributes a one-dimensional configuration variable. The collection of these variables is commonly referred to as the *kinematic state* of the robot.

- *Robot velocity:* the velocities of the robot and its joints describe how its configuration changes over time. These variables are commonly referred to as the *dynamic state*. A rigid robot moving in three-dimensional space can have up to six velocity variables, corresponding to its three translational and three rotational degrees of freedom. Dynamic state will play only a minor role in this book.

- *Environment objects:* the locations and features of surrounding objects are also part of the state. Objects may include trees, walls or even individual pixels within a larger surface. Their features may describe visual properties such as color and texture. Depending on the level of detail, a robotic environment may contain from a few dozen to hundreds of billions of state variables. In many applications, the locations of objects are assumed to be static. Some objects are represented as *landmarks*, meaning distinct and stationary environmental features that can be reliably recognized by the robot.

- *Moving objects and people:* the positions and velocities of other moving entities are also potential state variables. A robot is often not the only moving actor in its environment, and these entities possess their own kinematic and dynamic states.

- *Additional variables:* other aspects that may influence the robot's operation can also be included in the state. Examples include whether a sensor is malfunctioning or the remaining battery charge of a battery-powered robot.

The set of possible state variables is therefore extremely large and depends on the specific robotic application being considered.

=== Complete and incomplete state

#definition[Complete state][
A state $x_t$ is called *complete* if it contains all the information necessary to predict the future.

More precisely, knowledge of past states, measurements or control actions must not provide any additional information about future states once the current state $x_t$ is known.
]

Completeness does not imply that the future is deterministic. The evolution of the system may still be stochastic, but its probability distribution must depend on the past exclusively through the current state.

Processes satisfying this condition are called *Markov processes*. In the discrete-state case, they are commonly referred to as *Markov chains*.

#figure(
  image("../images/3/MC.png", width: 80%),
  caption: [A Markov chain is a discrete-state Markov process in which the system]
)

#definition[Markov process][A stochastic process is called a *Markov process* if the conditional probability distribution of future states depends only on the current state and not on past states.]

#definition[Markov chain][A *Markov chain* is a discrete-state Markov process in which the system transitions between a finite or countable set of states according to a probability distribution that depends only on the current state.] 



The notion of state completeness is mainly theoretical. In practice, specifying a complete state for a realistic robotic system is virtually impossible. A complete state would need to include not only all relevant aspects of the environment, but also the robot itself, its internal computer memory and even information about surrounding people that may influence future events.

Consequently, practical implementations consider only a subset of all possible state variables, selecting those that are relevant to the problem being addressed. Such a representation is called an *incomplete state*.

=== State spaces

In most robotics applications, the state is *continuous*, meaning that its variables take values over a continuum. A typical example is the robot pose, which can assume arbitrary position and orientation values relative to an external coordinate system.

In other situations, the state may be *discrete*, meaning that its variables take values from a finite or countable set. For example, a binary variable can represent whether a sensor is functioning correctly or is broken.

State spaces containing both continuous and discrete variables are called *hybrid state spaces*.

In most interesting robotic applications, the state changes over time. Throughout this notebook, time is assumed to be *discrete*, meaning that all relevant events are considered to occur at discrete time steps:

$ t = 0, 1, 2, dots $

If the robot starts operating at a specific instant, that initial instant is denoted by $t=0$.

=== Environment interaction

A robot interacts with its environment through two fundamental mechanisms:

- *Sensor measurements (perception):* Perception is the process by which a robot uses its sensors to gather information about the state of its environment. Examples include capturing camera images, performing range scans, or querying tactile sensors. The result of this interaction is called a measurement, also referred to as an observation or percept. Since sensor measurements typically arrive with some delay, they provide information about the environment's state at a previous moment in time.

- *Control actions*: Control actions change the state of the environment by applying forces through the robot's actuators. Examples include robot motion and object manipulation. Even when the robot does not actively move its motors, the environment may still change. Therefore, we assume that the robot always executes a control action, even if that action simply consists of remaining stationary. In practice, control actions and sensor measurements occur continuously and concurrently.

The robot can hypothetically maintain a record of all past sensor measurements and control actions. We refer to this collection as data, regardless of whether it is explicitly stored.

Accordingly, the robot has access to two types of data streams:

- *Measurement data:* provides information about the environment's state at a particular moment. Examples include camera images and range scans. For simplicity, we generally ignore small timing effects and assume that each measurement corresponds to a specific point in time. The measurement acquired at time $t$ is denoted by $z_t$.

  Throughout this notes, we simply assume that the robot takes exactly one measurement at a time. This assumption is mostly for notational
  convenience, as nearly all algorithms in this notes can easily be extended   to robots that can acquire variable numbers of measurements within a  single time step. 
  The notation:
  $ z_(t_1 : t_2) = z_(t_1), z_(t_1 + 1), z_(t_1 + 2), ..., z_(t_2) $
  denotes the set of all measurements acquired from time $t_1 $ to time $t_2$, for $t_1 <= t_2$.
- *Control data:* carry information about the change of state in the   environment. In mobile robotics, a typical example of control data is the velocity of a robot. 

  #note[Setting the velocity to 10 cm per second for the duration of 5 seconds suggests that the robot’s pose, after executing this motion
  command, is approximately 50 cm ahead of its pose before command execution. Thus, control conveys information regarding the change of state.]
  #definition[Oometry][*Odometry* is the use of data from motion sensors to estimate a system's change in position and orientation over time relative to a starting point]

  Odometers are an alternative source of control data. Although they are sensors, we treat odometry as control data because it measures the effect of a control action, providing information about the change in the robot's state.

  Control data is denoted by $u_t$, and it always corresponds to the change of state during the time interval $(t-1, t)$.

  A sequence of control data between two time steps $t_1$ and $t_2$, with $t_1 <= t_2$, is denoted by:
  $ u_(t_1:t_2) = u_(t_1), u_(t_1+1), u_(t_1+2) , dots, u_(t_2) $

  Since the environment can change even when the robot does not execute an explicit action, the passage of time itself represents a form of control information. Therefore, we assume that exactly one control data item exists for each time step, including the possibility of executing a do-nothing action.

The distinction between *measurement data* and *control data* is fundamental because they play different roles in state estimation:
- Perception (measurements) provides information about the environment's state, generally increasing the robot's knowledge and reducing uncertainty.
- Motion (control actions) tends to decrease the robot's knowledge because of noise in robot actuation and the stochastic nature of the environment, introducing uncertainty about the resulting state.
This distinction does not imply that perception and control occur separately in time. In practice, they take place concurrently. Their separation is introduced purely for conceptual and notational convenience.

=== Probabilistic Generative Laws

The evolution of state and measurements is governed by probabilistic laws.
In general, the state $x_t$ is generated stochastically from the state $x_t(−1)$. 

At first glance, the emergence of state $x_t$ might be conditioned on all
past states, measurements, and controls. Hence, the probabilistic law characterizing the evolution of state might be given by a probability distribution of the following form: 
$ p(x_t | x_(0:t−1),z_(1:t−1),u_(1:t)) $
where:
- $x_(0:t−1)$ represents the sequence of all past states from time 0 to time t−1,
- $z_(1:t−1)$ represents the sequence of all past measurements from time 1 to time t−1, and
- $u_(1:t)$ represents the sequence of all past control actions from time 1 to time t.

Notice that through no particular motivation we assume here that the robot executes a control action $u_1$ first, and then takes a measurement $z_1$.

An important insight is the following: If the state x is complete then it is a sufficient summary of all that happened in previous time steps. In particular, $x_(t−1)$ is a sufficient statistic of all previous controls and measurements up to this point in time, that is, $u_(1:t−1)$ and $z_(1:t−1)$. 

From all the variables in the expression above, only the control $u_t$ matters if we know the state $x_(t−1)$.

In probabilistic terms, this insight is expressed by the following equality:
$ p(x_t | x_(0:t−1),z_(1:t−1),u_(1:t))= p(x_t | x_(t−1),u_t) $

The property expressed by this equality is an example of conditional independence. 

It states that certain variables are independent of others if one knows
the values of a third group of variables, the conditioning variables. 

One might also want to model the process by which measurements are being generated. Again, if $x_t$ is complete, we have an important conditional
independence:
$ p(z_t | x_(0:t),z_(1:t−1),u_(1:t))= p(z_t | x_t) $

In other words, the state $x_t$ is sufficient to predict the (potentially noisy) measurement $z_t$. Knowledge of any other variable, such as past measurements, controls, or even past states, is irrelevant if $x_t$ is complete.

The probability $p(x_t | x_(t-1), u_t)$ is the state transition probability. It specifies how the environmental state evolves
over time as a function of robot controls $u_t$. 

Robot environments are stochastic, which is reflected by the fact that $p(x_t | x_(t-1), u_t)$ is a probability distribution, not a deterministic function. 

Sometimes the state transition distribution does not depend on the time index $t$, in which case we may write it as:
$ p(x' | u, x) $
where $x'$ is the successor and $x$ the predecessor state.

The probability $p(z_t | x_t)$ is called the measurement probability. It also may not depend on the time index t, in which case it shall be written as p(z | x). 

The measurement probability specifies the probabilistic law according
to which measurements z are generated from the environment state x. It is
appropriate to think of measurements as noisy projections of the state.
#note[The state transition probability and the measurement probability together describe the dynamical stochastic system of the robot and its environment.]

#figure(
  image("../images/3/bayes_network.png", width: 60%),
  caption: [The dynamic Bayes network that characterizes the evolution of controls, states, and measurements],
)

The state at time t is stochastically dependent on the state at time t − 1 and the control $u_t$.
The measurement $z_t$ depends stochastically on the state at time t.

Such a temporal generative model is also known as hidden Markov model (HMM) or dynamic Bayes network (DBN).

#definition[Hidden Markov model][A *hidden Markov model* (HMM) is a statistical model that describes a system evolving over time, where the system's state is not directly observable (hidden) but can be inferred through observable measurements that depend probabilistically on the hidden state.]

#definition[Dynamic Bayes network][A *dynamic Bayes network* (DBN) is a graphical model that represents the probabilistic dependencies among a set of random variables evolving over time, where the state at each time step is conditionally dependent on the previous state and control inputs, and measurements are conditionally dependent on the current state.]

=== Belief distribution

Another fundamental concept in probabilistic robotics is the belief, which represents the robot's internal knowledge about the state of its environment.

Since the true state cannot be measured directly, the robot must infer it from available data. 

#example[For example, a robot's actual pose might be:
$
x_t = (14.12, 12.7, 45°)
$

in a global coordinate system. However, the robot cannot directly know its exact pose, since position and orientation are not directly measurable, not even with GPS. Instead, it must estimate its state using sensor measurements and control data.]

Therefore, we distinguish between the true state of the environment and the robot's belief about that state. 

#note[In the literature, belief is also referred to as state of knowledge or information state (not to be confused with the information vector and information matrix introduced later).]

In probabilistic robotics, beliefs are represented through conditional probability distributions. A belief distribution assigns a probability (or probability density) to each possible hypothesis about the true state.

More precisely, belief distributions are posterior probability distributions over state variables, conditioned on the available data.

The belief over a state variable $x_t$ is denoted by:
$ "bel"(x_t) $
and is defined as:
$ "bel"(x_t) = p(x_t | z_(1:t), u_(1:t)) $
where $z_(1:t)$ and $u_(1:t)$ represent all measurements and control data available up to time t.

This posterior is the probability distribution over the state $x_t$ at time t, conditioned on all past measurements $z_(1:t)$ and all past controls $u_(1:t)$.

By default, we assume that the belief is calculated after incorporating the current measurement $z_t$.

However, it is sometimes useful to calculate the posterior before incorporating the current measurement, immediately after executing the control action $u_t$. 

This distribution is denoted by:
$
overline("bel")(x_t) = p(x_t | z_(1:t-1), u_(1:t) )
$

This distribution is called the prediction in probabilistic filtering because it estimates the state at time $t$ using the previous posterior belief and the latest control action, without incorporating the current measurement $z_t$.

The process of calculating the predicted belief from the previous posterior belief is called the prediction step. Incorporating the new measurement to obtain the updated belief is called correction or the measurement update:
$
"bel"(x_t) arrow.l "measurement update"(overline("bel")(x_t))
$

#figure(
  cetz.canvas(length: 0.8cm, {
    import cetz.draw: *

    // Belief precedente
    rect(
      (-4, 5), (4, 6.7),
      fill: rgb("#E8F1FC"),
      stroke: rgb("#5B9BD5"),
      radius: 5pt
    )
    content((0, 6.2), [
      #text(fill: rgb("#5B9BD5"))[*Posterior Belief*] 
    ])

   content((0, 5.5), [
      $ "bel"(x_(t-1)) $
    ])
    // Prediction
    line((0, 5), (0, 4.3), stroke: 1.2pt + gray)
    line((0, 4.3), (0, 3.9), mark: (end: "stealth"), stroke: 1.2pt + gray)

    rect(
      (-4, 1.8), (4, 3.9),
      fill: rgb("#FFF4D6"),
      stroke: rgb("#D6A32A"),
      radius: 5pt
    )
    content((0, 3.5), [
      #text(fill: rgb("#D6A32A"))[*Prediction*]
    ])

    content((0, 2.9), [
      *Apply control(u_t)*
    ])

    content((0, 2.3), [
      $ overline("bel")(x_t) $
    ])

    // Correction
    line((0, 1.8), (0, 1.1), stroke: 1.2pt + gray)
    line((0, 1.1), (0, 0.7), mark: (end: "stealth"), stroke: 1.2pt + gray)

    rect(
      (-4, -1.5), (4, 0.7),
      fill: rgb("#E5F5EA"),
      stroke: rgb("#52A36B"),
      radius: 5pt
    )
    content((0, 0.3), [
      #text(fill: rgb("#52A36B"))[*Correction*] \
    ])
    content((0, -0.4), [
      *Incorporate the measurement($z_t$)* 
    ])
    content((0, -1.1), [
      $ "bel"(x_t) $
    ])
  }),
  caption: [Prediction and correction steps in recursive state estimation.]
)


== Bayes Filters

The most general algorithm for calculating beliefs is given by the Bayes filter algorithm.

=== Bayes filter algorithm

This algorithm calculates the belief distribution $"bel"$ from measurement and control data.

We will first state the basic algorithm and then will elucidate it with a numerical example. After that, we will derive it mathematically from the assumptions made so far.

The Bayes filter is a *recursive algorithm*: the belief distribution at time $t$ is computed using the belief estimated at the previous time step, together with the latest control input and sensor measurement:

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The general algorithm for Bayes filtering],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[
      + *Algorithm Bayes_filter(bel($x_(t-1)$), $u_t$, $z_t$):*
      + $quad$ for all $x_t$ do
      + $quad quad$ $overline("bel")(x_t) = integral p(x_t | u_t, x_(t-1)) "bel"(x_(t-1)) d x_(t-1)$
      + $quad quad$ $"bel"(x_t) = eta p(z_t | x_t) overline("bel")(x_t)$
      + $quad$ end for
      + return $"bel"(x_t)$
    ]
  ]
]

- *Prediction (control update):* in line 3, the algorithm processes the control input $u_t$ to estimate the belief over the current state $x_t$, starting from the previous belief over $x_(t-1)$.

  Specifically, it computes the integral of the product between the prior belief and the motion model:

  $ overline("bel")(x_t) = integral p(x_t | u_t, x_(t-1)) "bel"(x_(t-1)) d x_(t-1) $

  The integral is necessary because the previous state $x_(t-1)$ is generally uncertain and can assume multiple possible values. Therefore, the robot cannot calculate the probability of reaching $x_t$ by considering only one previous state. Instead, it must account for *all possible previous states*.

  The integral performs this operation by summing the contributions of every possible previous state, weighted by two factors:

  - $ "bel"(x_(t-1)) $ the probability that the robot was in the previous state $x_(t-1)$.
  - $ p(x_t | u_t, x_(t-1)) $ the probability of reaching the current state $x_t$ from $x_(t-1)$, given the control input $u_t$.

  Thus, each possible previous state contributes to the predicted belief proportionally to how likely that state was and how likely the corresponding transition is.

  In continuous state spaces, this accumulation is expressed through an *integral*. In discrete state spaces, the integral is replaced by a *summation* over all possible previous states:

  $ sum_(x_(t-1)) p(x_t | u_t, x_(t-1)) "bel"(x_(t-1)) $

  The result is the predicted belief  $overline("bel")(x_t)$, which represents the robot's estimate of its current state before incorporating the latest sensor measurement.

- *Correction (measurement update):* in line 4, the algorithm incorporates the latest sensor measurement $z_t$ by multiplying the predicted belief by the observation model $p(z_t | x_t)$.

  This operation is performed for every hypothetical state $x_t$. States that are more consistent with the observed measurement receive a higher probability, while states that are less consistent receive a lower probability.

  However, the resulting product is generally not a valid probability distribution, since its integral may not equal one. Therefore, a normalization factor $eta$ is introduced to ensure that the final belief distribution integrates to one:

  $ "bel"(x_t) = eta p(z_t | x_t) overline("bel")(x_t) $

  The normalization factor is chosen as:

  $ eta = 1 / (integral p(z_t | x_t) overline("bel")(x_t) d x_t) $

  The resulting distribution represents the updated belief about the robot's state after incorporating the latest measurement.

The two steps are applied recursively: the resulting belief $"bel"(x_t)$ becomes the input belief for the next iteration, allowing the robot to continuously estimate its state over time.

=== Initial belief

Since the Bayes filter is recursive, it requires an initial belief distribution $"bel"(x_0)$ at time $t=0$, which acts as a *boundary condition* for the estimation process.

The initial belief depends on the available knowledge about the initial state:

- *Complete knowledge:* if the initial state $x_0$ is known with certainty, the belief is initialized using a *point mass distribution*, which assigns all probability mass to the known state and zero probability everywhere else.

- *Complete ignorance:* if nothing is known about the initial state, a *uniform distribution* can be used over its domain, assigning equal probability to all possible states. Alternatively, a distribution from the Dirichlet family can be employed.

- *Partial knowledge:* if some information about the initial state is available, it can be represented through a non-uniform probability distribution, assigning different probabilities to different possible states.

In practice, complete knowledge and complete ignorance are the two most common initialization cases.

=== Limitations of the Bayes filter

The general Bayes filter algorithm cannot be directly implemented for arbitrary estimation problems. Its practical implementation requires that the operations involved in the algorithm can be computed efficiently.

In particular, one of the following conditions must hold:

- The integral in the prediction step and the multiplication in the correction step can be computed in *closed form*.
- The state space is *finite*, allowing the integral in the prediction step to be replaced by a finite summation.

For more complex estimation problems, these conditions may not hold, requiring the use of approximate filtering techniques.

#example[Door state estimation][
Consider a robot estimating the state of a door using its camera. To simplify the problem, assume that the door can be in only two possible states: *open* or *closed*. Furthermore, only the robot can change the state of the door.

#figure(
image("../images/3/robot2.png", width: 30%)
)

Initially, the robot does not know the state of the door. Therefore, it assigns equal prior probabilities to the two possible states:

$ "bel"(X_0 = "open") = 0.5 $

$ "bel"(X_0 = "closed") = 0.5 $


The robot's sensors are noisy, meaning that their measurements are not always correct. Their reliability is described by the following conditional probabilities:

- If the door is open:

  $ p(Z_t = "sense_open" | X_t = "open") = 0.6 $

  $ p(Z_t = "sense_closed" | X_t = "open") = 0.4 $

- If the door is closed:

  $ p(Z_t = "sense_open" | X_t = "closed") = 0.2 $

  $ p(Z_t = "sense_closed" | X_t = "closed") = 0.8 $

These probabilities indicate that the sensor is relatively reliable when detecting a closed door, with an error probability of $0.2$. However, when the door is open, the probability of an incorrect measurement increases to $0.4$.

The robot can use its manipulator to push the door open. The resulting state depends on both the previous state and the applied control.

If the robot executes the action $u_t = "push"$:

- If the door is already open, it remains open with certainty.
- If the door is closed, the robot has a probability of $0.8$ of successfully opening it.

The corresponding transition probabilities are:

$ p(X_t = "open" | U_t = "push", X_(t-1) = "open") = 1 $

$ p(X_t = "closed" | U_t = "push", X_(t-1) = "open") = 0 $

$ p(X_t = "open" | U_t = "push", X_(t-1) = "closed") = 0.8 $

$ p(X_t = "closed" | U_t = "push", X_(t-1) = "closed") = 0.2 $

Alternatively, the robot can choose not to use its manipulator, executing the action $u_t = "do_nothing"$. In this case, the state of the door does not change:

$ p(X_t = "open" | U_t = "do_nothing", X_(t-1) = "open") = 1 $

$ p(X_t = "closed" | U_t = "do_nothing", X_(t-1) = "open") = 0 $

$ p(X_t = "open" | U_t = "do_nothing", X_(t-1) = "closed") = 0 $

$ p(X_t = "closed" | U_t = "do_nothing", X_(t-1) = "closed") = 1 $
]
#block(
  breakable: true,
  fill: palettes.light.eg.transparentize(84%),
  stroke: (left: 2.5pt + palettes.light.eg),
  inset: 12pt,
)[
*First iteration: $t = 1$*

Suppose that at time $t=1$, the robot takes no control action and observes an open door:

$ u_1 = "do_nothing" quad z_1 = "sense_open" $

The Bayes filter uses the initial belief $"bel"(X_0)$, the control input $u_1$, and the measurement $z_1$ to calculate the posterior belief $"bel"(X_1)$.

Since the state space is finite, the integral in the prediction step is replaced by a finite summation over all possible previous states:

$ overline("bel")(x_1) = sum_(x_0) p(x_1 | u_1, x_0) "bel"(x_0) $

Expanding the summation for the two possible states:

$ overline("bel")(x_1) = $

$ p(x_1 | U_1 = "do_nothing", X_0 = "open") "bel"(X_0 = "open") \ + p(x_1 | U_1 = "do_nothing", X_0 = "closed") "bel"(X_0 = "closed") $

We can now calculate the predicted belief for each possible state of $X_1$.

*Case 1: $X_1 = "open"$*

$ overline("bel")(X_1 = "open") = $

$ 1 dot 0.5 + 0 dot 0.5 = 0.5 $

*Case 2: $X_1 = "closed"$*

$ overline("bel")(X_1 = "closed") = $

$ 0 dot 0.5 + 1 dot 0.5 = 0.5 $

The predicted belief is therefore:

$ overline("bel")(X_1 = "open") = 0.5 $

$ overline("bel")(X_1 = "closed") = 0.5 $

The predicted belief is identical to the initial belief because the action `do_nothing` does not change the state of the door. Furthermore, the door cannot change its state autonomously in this example.


The prediction step does not incorporate the sensor measurement. Therefore, the robot must now update its belief using the observation $z_1 = "sense_open"$.

According to the correction step of the Bayes filter:

$ "bel"(x_1) = eta p(z_1 | x_1) overline("bel")(x_1) $

For the two possible states, we obtain:

*Case 1: $X_1 = "open"$*

$ "bel"(X_1 = "open") = $

$ eta p(Z_1 = "sense_open" | X_1 = "open") overline("bel")(X_1 = "open") $

$ = eta dot 0.6 dot 0.5 = eta dot 0.3 $

*Case 2: $X_1 = "closed"$*

$ "bel"(X_1 = "closed") = $

$ eta p(Z_1 = "sense_open" | X_1 = "closed") overline("bel")(X_1 = "closed") $

$ = eta dot 0.2 dot 0.5 = eta dot 0.1 $

The normalization factor $eta$ is calculated by requiring that the probabilities sum to one:

$ eta = (0.3 + 0.1)^(-1) = 2.5 $

Therefore, the final posterior belief becomes:

$ "bel"(X_1 = "open") = 2.5 dot 0.3 = 0.75 $

$ "bel"(X_1 = "closed") = 2.5 dot 0.1 = 0.25 $

After incorporating the measurement, the robot believes that the door is open with probability $0.75$ and closed with probability $0.25$.

Notice that the measurement has changed the belief even though the robot did not perform any action. This happens because the sensor provides new information about the state of the door.

*Second iteration: $t = 2$*

The Bayes filter can now be applied recursively using the posterior belief from the previous iteration:

$ "bel"(X_1 = "open") = 0.75 $

$ "bel"(X_1 = "closed") = 0.25 $

Suppose that at time $t=2$, the robot pushes the door and observes an open door:

$ u_2 = "push" quad z_2 = "sense_open" $

*Prediction step*

First, the robot calculates the predicted belief using the motion model:

$ overline("bel")(x_2) = sum_(x_1) p(x_2 | u_2, x_1) "bel"(x_1) $

For the two possible states:

*Case 1: $X_2 = "open"$*

$ overline("bel")(X_2 = "open") = $

$ 1 dot 0.75 + 0.8 dot 0.25 = 0.95 $

*Case 2: $X_2 = "closed"$*

$ overline("bel")(X_2 = "closed") = $

$ 0 dot 0.75 + 0.2 dot 0.25 = 0.05 $

The predicted belief is therefore:

$ overline("bel")(X_2 = "open") = 0.95 $

$ overline("bel")(X_2 = "closed") = 0.05 $

The probability of the door being open increases because the robot has attempted to push it open.

*Measurement update*

The robot now incorporates the measurement $z_2 = "sense_open"$:

$ "bel"(x_2) = eta p(z_2 | x_2) overline("bel")(x_2) $

For the two possible states:

$ "bel"(X_2 = "open") = eta dot 0.6 dot 0.95 = eta dot 0.57 $

$ "bel"(X_2 = "closed") = eta dot 0.2 dot 0.05 = eta dot 0.01 $

The normalization factor is:

$ eta = (0.57 + 0.01)^(-1) = 1 / 0.58 approx 1.724 $

Consequently, the posterior belief becomes:

$ "bel"(X_2 = "open") approx 0.983 $

$ "bel"(X_2 = "closed") approx 0.017 $

At this point, the robot believes that the door is open with probability approximately $0.983$.

At first glance, a probability of $0.983$ may appear sufficiently high to accept the hypothesis that the door is open and act accordingly.

However, simply selecting the most probable state and ignoring the remaining possibilities may lead to unnecessarily high costs.

For example, if incorrectly assuming that a closed door is open causes the robot to collide with it, even a relatively unlikely hypothesis must be considered during decision making.

Therefore, the robot should maintain the entire belief distribution rather than considering only the most probable state.

This is particularly important in safety-critical applications. For instance, an autonomous aircraft should not ignore a $0.017$ probability of a dangerous event simply because the probability of the alternative is $0.983$.

The belief distribution provides a representation of uncertainty that can be used to make decisions while accounting for the possible consequences of incorrect assumptions.]

=== The Markov Assumption

The *Markov assumption*, also called the *complete state assumption*, states that the past and the future are conditionally independent given the current state $x_t$.

In other words, once the current state is known, all relevant information from the past is assumed to be summarized by that state. Therefore, future states and measurements do not depend directly on previous states or observations:

$ p(x_(t+1) | x_t, x_(t-1), dots) = p(x_(t+1) | x_t) $

This assumption is fundamental to Bayes filters because it allows the estimation process to be recursive: the current belief is sufficient to compute the next belief, without having to retain the entire history of states and measurements.

*Violations of the Markov assumption*

In mobile robot localization, the state $x_t$ represents the robot's pose relative to a fixed map. However, several factors may influence sensor measurements or state transitions without being explicitly represented in the state:

- *Unmodeled environmental dynamics:* elements not included in the state, such as moving people, may systematically affect sensor measurements.
- *Inaccurate probabilistic models:* errors in the measurement model $p(z_t | x_t)$ or the state transition model $p(x_t | u_t, x_(t-1))$, for example due to inaccuracies in the map.
- *Approximation errors:* approximating belief distributions using representations such as grids or Gaussians may introduce errors that affect subsequent estimates.
- *Software variables:* variables in the robot control software, such as a target location, may influence multiple control commands and introduce dependencies across time.

In principle, these additional variables could be included in the state representation. However, doing so increases the computational complexity of the Bayes filter. Consequently, incomplete state representations are often preferred.

In practice, Bayes filters have been found to be surprisingly robust to violations of the Markov assumption. Nevertheless, when defining the state $x_t$, one should ensure that the effects of unmodeled variables are as close to random as possible, rather than introducing systematic dependencies.

=== Representation and Computation

Bayes filters can be implemented through several different techniques, each based on different assumptions about the measurement model, the state transition model, and the initial belief.

These assumptions determine the form of the resulting posterior distributions and influence the computational characteristics of the corresponding algorithms.

In general, *exact belief computation is possible only in highly specialized cases*. For most robotics problems, belief distributions must therefore be approximated. Choosing a suitable approximation is challenging because no single representation is optimal for every problem.

The main criteria to consider when selecting an approximation are:

1. *Computational efficiency.*

   Different representations have different computational costs. For example, linear Gaussian approximations allow beliefs to be computed in time polynomial in the dimension of the state space, whereas other approaches may require exponential time.

   Particle-based techniques have an *anytime* property: their computational cost can be adjusted by changing the number of particles, allowing a trade-off between computational efficiency and estimation accuracy.

2. *Accuracy of the approximation.*

   Some representations can approximate a wider range of probability distributions than others.

   - *Linear Gaussian representations* are limited to unimodal distributions and cannot accurately represent multiple distinct hypotheses.
   - *Histogram representations* can represent multimodal distributions, although their accuracy is limited by the discretization of the state space.
   - *Particle representations* can approximate a wide range of distributions, but achieving a desired accuracy may require a large number of particles.

3. *Ease of implementation.*

   Implementation complexity depends on several factors, particularly the structure of the measurement probability $p(z_t | x_t)$ and the state transition probability $p(x_t | u_t, x_(t-1))$.

   Particle representations often provide surprisingly simple implementations for complex nonlinear systems, which is one of the reasons for their popularity.

The following chapters introduce concrete algorithms derived from the Bayes filter. These techniques differ significantly in their assumptions, computational efficiency, accuracy, and implementation complexity.

== Gaussian Filters
Gaussian filters are a class of Bayes filters which, historically, constitute the earliest tractable implementations of the Bayes filter for continuous spaces. 
#definition[Gaussian filter][A *Gaussian filter*  is a type of Bayes filter that assumes the belief distribution can be approximated by a Gaussian distribution, allowing for efficient computation of the prediction and correction steps using linear algebra operations.]

Gaussian techniques all share the basic idea that beliefs are represented by multivariate normal distributions:
$ p(x) = 1/(det(2 pi Sigma)) exp(-1/2 (x - mu)^T Sigma^-1 (x - mu)) $
This density over the variable x is characterized by two sets of parameters:
The mean $mu$ and the covariance matrix $Sigma$. The mean $mu$ is a vector that possesses the
same dimensionality as the state x. The covariance is a quadratic matrix that
is symmetric and positive-semidefinite. Its dimension is the dimensionality
of the state x squared. Thus, the number of elements in the covariance matrix
depends quadratically on the number of elements in the state vector.

Gaussian distributions are unimodal, meaning that they have only one maximum (mode). This makes them well suited for tracking problems in robotics, where the estimated state is usually concentrated around the true state, with only a small degree of uncertainty.

However, Gaussians are less suitable for global estimation problems, where multiple possible states may exist. In these cases, the posterior distribution can have several distinct modes, each representing a different hypothesis about the robot's state.

The representation of a Gaussian distribution using its mean and covariance is called the *moments parameterization*. 

#definition[Moments parameterization][The *moments parameterization* of a Gaussian distribution is a representation that uses the mean vector and covariance matrix to describe the distribution's characteristics.]

This name comes from the fact that the mean and covariance correspond to the *first* and *second moments* of a probability distribution, respectively. For a Gaussian distribution, all higher-order central moments beyond the second are zero.

An alternative representation is the *canonical parameterization*, also known as the *natural parameterization*.

#definition[Canonical parametrization][The *canonical distribution* of a Gaussian distribution is a representation that uses the precision matrix (the inverse of the covariance matrix) and the precision-weighted mean to describe the distribution's characteristics.]

#definition[Precision matrix][The *precision matrix* of a Gaussian distribution is the inverse of the covariance matrix, representing the distribution's concentration and providing information about the relationships between variables.]

#definition[Precision-weighted mean][The *precision-weighted mean* of a Gaussian distribution is the product of the precision matrix and the mean vector, providing a representation that emphasizes the influence of more certain variables.]

#definition[Natural parameterization][The *natural parameterization* of a Gaussian distribution is an alternative representation that uses the precision matrix and the precision-weighted mean to describe the distribution's characteristics.]

These two parameterizations are mathematically equivalent because there is a one-to-one (bijective) mapping between them, allowing us to convert from one representation to the other.

However, they have different computational advantages. They can be viewed as duals of each other: operations that are simple and efficient in the moments parameterization may become more complex in the canonical parameterization, and vice versa.

== Kalman Filters
Kalman filters are a specific type of Gaussian filter that assume linear dynamics and Gaussian noise. They provide an efficient recursive solution to the linear quadratic estimation problem.

=== Linear Gaussian Systems
Probably the best studied technique for implementing Bayes filters is the
Kalman filter, or (KF). The Kalman filter was invented by Swerling (1958) and
Kalman (1960) as a technique for filtering and prediction in linear Gaussian
systems, which will be defined in a moment. 

#definition[Linear Gaussian system][A *linear Gaussian system* is a dynamical system in which the state transition and observation models are linear functions of the state and control inputs, and the process and observation noise are Gaussian distributed.]

The Kalman filter implements belief computation for continuous states. It is not applicable to discrete or hybrid state spaces.

The Kalman filter represents beliefs by the moments parameterization: at time t, the belief is represented by the the mean $mu_t$ and the covariance $Sigma_t$.

#definition[Gaussian posterior][A *Gaussian posterior* is a probability distribution that results from applying Bayes' theorem to a prior Gaussian distribution and a likelihood function, yielding a posterior distribution that is also Gaussian.]

Posteriors are Gaussian if the following three properties hold, in addition to
the Markov assumptions of the Bayes filter: 

+ The *state transition probability* describes how the robot's state changes from time $t-1$ to time $t$, given the previous state and the control input:

  $ p(x_t | u_t, x_(t-1)) $

  In a Kalman filter, the state transition is assumed to be a *linear function* of the previous state and the control input, with additional Gaussian noise. This is expressed by:

  $ x_t = A_t x_(t-1) + B_t u_t + epsilon_t $

  where:
  - $x_t$ is the state vector at time $t$.
  - $x_(t-1)$ is the state vector at the previous time step.
  - $u_t$ is the control vector applied at time $t$.
  - $A_t$ is the state transition matrix, describing how the previous state influences the new state.
  - $B_t$ is the control matrix, describing how the control input affects the new state.
  - $epsilon_t$ is a Gaussian random vector representing the uncertainty introduced during the state transition.

  #definition[Linear Gaussian model][
  This model is called a *linear Gaussian model* because the state transition is linear in the state and control variables, with additive Gaussian noise.]

  A constant additive term could also be included in the equation, but it is omitted here because it does not affect the concepts discussed.

  Both the state and control variables are represented as column vectors:

  $ x_t = mat(x_(1,t); x_(2,t); dots.v; x_(n,t)) quad "and" quad u_t = mat(u_(1,t); u_(2,t); dots.v; u_(m,t)) $

  The matrices $A_t$ and $B_t$ have the following dimensions:

  - $A_t$ is an $n times n$ square matrix, where $n$ is the dimension of the state vector.
  - $B_t$ is an $n times m$ matrix, where $m$ is the dimension of the control vector.

  Multiplying the state and control vectors by these matrices allows the model to express their linear contributions to the new state.

  Therefore, *Kalman filters assume linear system dynamics*, meaning that the new state is obtained through a linear combination of the previous state and the control input.

  The random variable $epsilon_t$ represents the uncertainty associated with the state transition. It is a Gaussian random vector with:

  - Zero mean: $E[epsilon_t] = 0$.
  - Covariance matrix: $R_t$.

  Since the noise affects the state vector, it has the same dimension $n$ as the state itself.

  We can therefore express the noise distribution as:

  $ epsilon_t ~ cal(N)(0, R_t) $

  The state transition equation also defines the probability distribution $p(x_t | u_t, x_(t-1))$.

  Since the noise is Gaussian, the resulting state transition probability is also a *multivariate Gaussian distribution*.

  Its parameters are:
  - *Mean:* $A_t x_(t-1) + B_t u_t$.
  - *Covariance:* $R_t$.

  Thus, the probability distribution can be written as:

  $ p(x_t | u_t, x_(t-1)) = \ 1 / sqrt((2 pi)^n det(R_t)) exp(-1/2 (x_t - A_t x_(t-1) - B_t u_t)^T R_t^(-1) (x_t - A_t x_(t-1) - B_t u_t)) $

  This expression describes the probability of reaching a particular state $x_t$, given the previous state and the applied control input.

  The covariance matrix $R_t$ determines how uncertain the state transition is: larger covariance values indicate greater uncertainty, while smaller values indicate a more predictable transition.
+ The measurement probability $p(z_t | x_t)$ must also be linear in its arguments, with added Gaussian noise:
  $ z_t = C_t x_t + δ_t $
  Here:
  -  $C_t$ is a matrix of size $k times n$, where $k$ is the dimension of the measurement vector $z_t$. 
  - The vector $delta_t$ describes the measurement noise. The distribution of $delta_t$ is a multivariate Gaussian with zero mean and covariance $Q_t$.

  The measurement probability is thus given by the following multivariate
  normal distribution:
    $ p(z_t | x_t) = 1 / sqrt(det(2 pi Q_t)) exp(-1/2 (z_t - C_t x_t)^T Q_t^(-1) (z_t - C_t x_t)) $

+ Finally, the initial belief bel($x_0$) must be normally distributed. ù

We will denote the mean of this belief by $mu_0$ and the covariance by $Sigma_0$:
$ "bel"(x_0) = p(x_0) = 1/sqrt(2 pi Sigma_0) exp(-1/2 (x_0 - mu_0)^T Sigma_0^(-1) (x_0 - mu_0)) $

These three assumptions are sufficient to ensure that the posterior bel($x_t$) is always a Gaussian, for any point in time t. 

=== The Kalman Filter Algorithm
The Kalman filter represents the belief $"bel"(x_t)$ at time $t$ using two parameters:

- *Mean* $mu_t$, representing the estimated state.
- *Covariance* $Sigma_t$, representing the uncertainty associated with the estimate.

#figure(
    kind: "algorithm",
    supplement: [Algorithm],
    caption: [The Kalman filter algorithm],
  )[
    #set text(font: "New Computer Modern", size: 9pt)
    #block(
      inset: 10pt,
      stroke: 0.5pt,
      radius: 3pt,
    )[
      #align(left)[
        + *Algorithm Kalman_filter*($mu_(t-1), Sigma_(t-1), u_t, z_t$)
        + $quad overline(mu)_t = A_t mu_(t-1) + B_t u_t$
        + $quad  overline(Sigma)_t = A_t Sigma_(t-1) A_t^T + R_t$
        + $quad  K_t = overline(Sigma)_t C_t^T (C_t overline(Sigma)_t C_t^T + Q_t)^(-1)$
        + $quad  mu_t = overline(mu)_t + K_t (z_t - C_t overline(mu)_t)$
        + $quad Sigma_t = (I - K_t C_t) overline(Sigma)_t$
        + *Return:* $mu_t, Sigma_t$
      ]
    ]
  ]


The input of the Kalman filter is the belief at time $t-1$, represented by $mu_(t-1)$ and $Sigma_(t-1)$. To update these parameters, the filter requires the control $u_t$ and the measurement $z_t$.

The output is the updated belief at time $t$, represented by $mu_t$ and $Sigma_t$.

==== Prediction step

In lines 2 and 3 of the algorithm, the *predicted belief* $overline("bel")(x_t)$ is calculated. It represents the belief about the state one time step later, before incorporating the new measurement $z_t$.

This prediction is obtained by incorporating the control $u_t$ into the previous belief.

The predicted mean is updated using the deterministic version of the state transition function, with the previous mean $mu_(t-1)$ substituted for the state $x_(t-1)$:

$ overline(mu)_t = A_t mu_(t-1) + B_t u_t $

The covariance update takes into account the fact that the current state depends on the previous state through the linear matrix $A_t$:

$ overline(Sigma)_t = A_t Sigma_(t-1) A_t^T + R_t $

The matrix $A_t$ is multiplied twice into the covariance because covariance is a quadratic quantity. The matrix $R_t$ accounts for the uncertainty introduced by the motion model.

==== Measurement update step

The predicted belief is subsequently transformed into the *posterior belief* by incorporating the measurement $z_t$, as described in lines 4 through 6.

First, the *Kalman gain* $K_t$ is computed. It specifies the degree to which the new measurement should influence the updated state estimate.

The Kalman gain is calculated as:

$ K_t = overline(Sigma)_t C_t^T (C_t overline(Sigma)_t C_t^T + Q_t)^(-1) $

where $Q_t$ represents the measurement noise covariance.

Next, the mean is updated by adjusting the predicted mean according to the Kalman gain and the difference between the actual measurement $z_t$ and the predicted measurement $C_t overline(mu)_t$:

$ mu_t = overline(mu)_t + K_t (z_t - C_t overline(mu)_t) $

The difference between the actual measurement and the expected measurement is called the *innovation*:

$ "innovation" = z_t - C_t overline(mu)_t $

The innovation represents the discrepancy between what the sensor actually measures and what the measurement model predicts.

Finally, the covariance of the posterior belief is updated to account for the information gained from the measurement:

$ Sigma_t = (I - K_t C_t) overline(Sigma)_t $

This update reduces the uncertainty of the state estimate, since incorporating a measurement provides additional information about the system.

==== Computational complexity

The Kalman filter is computationally efficient.

For current state-of-the-art algorithms, the computational complexity of matrix inversion is approximately $O(d^(2.4))$, where $d$ is the dimension of a $d times d$ matrix.

Each iteration of the Kalman filter algorithm has a lower-bound complexity of approximately $O(k^(2.4))$, where $k$ is the dimension of the measurement vector $z_t$. This complexity comes from the matrix inversion required when computing the Kalman gain in line 4.


Even when considering certain sparse updates, the computational complexity is at least $O(n^2)$, where $n$ is the dimension of the state space. This is due to the matrix multiplication in line 6, although the matrix $K_t C_t$ may be sparse.

In many applications, such as the robot mapping problems, the measurement space has a much lower dimensionality than the state space. Consequently, the update is dominated by the $O(n^2)$ operations.



#figure(
  image("../images/3/kalman_belief.png", width: 95%),
  caption: [Illustration of Kalman filters: (a) initial belief, (b) a measurement (in bold)
with the associated uncertainty, (c) belief after integrating the measurement into the
belief using the Kalman filter algorithm, (d) belief after motion to the right (which
introduces uncertainty), (e) a new measurement with associated uncertainty, and (f)
the resulting belief.]
)

=== Illustration

The Kalman filter can be illustrated through a one-dimensional robot localization example, where the robot moves along a horizontal axis.

==== Measurement update

Initially, the robot has a *prior belief* about its position, represented by a Gaussian distribution.

The robot obtains a sensor measurement (e.g., from GPS), also represented by a Gaussian distribution:

- The *mean* corresponds to the position estimated by the sensor.
- The *variance* represents the uncertainty of the measurement.

Combining the prior belief with the measurement produces a *posterior belief*:

- Its mean lies between the means of the prior and the measurement.
- Its uncertainty is smaller than that of either contributing Gaussian.

This illustrates how integrating information from independent sources reduces uncertainty.

==== Prediction step

When the robot moves to the right, its uncertainty increases due to the stochastic nature of the state transition.

The prediction step:

- Shifts the Gaussian distribution according to the robot's movement.
- Increases its variance to account for motion uncertainty.

The robot then receives another sensor measurement, which is incorporated through another measurement update, producing a new posterior belief with reduced uncertainty.

==== Key observation

The Kalman filter alternates between two operations:

- *Prediction (control update):* incorporates the robot's action into the belief, shifting its mean and increasing uncertainty.
- *Measurement update:* incorporates sensor information, correcting the estimated state and decreasing uncertainty.

#note[
The *prediction step increases uncertainty*, while the *measurement update decreases uncertainty*. This alternation is the fundamental principle behind the Kalman filter.
]

== Extended Kalman Filter
The extended Kalman filter (EKF) is a variant of the Kalman filter that can handle nonlinear systems. It linearizes the nonlinear functions around the current estimate to apply the Kalman filter equations.

=== Why do we need to linearize?
The assumptions that observations are linear functions of the state and that the next state is a linear function of the previous state are crucial for the correctness of the Kalman filter.

An important property used in the derivation of the Kalman filter is that *any linear transformation of a Gaussian random variable results in another Gaussian random variable*. The efficiency of the Kalman filter is due to the fact that the parameters of the resulting Gaussian can be computed in closed form.

==== Linear transformation of a Gaussian

Consider a one-dimensional Gaussian random variable:

$ X tilde cal(N)(mu, sigma^2) $

Suppose that $X$ is passed through the linear function:

$ y = a_x + b $

The resulting random variable $Y$ is also Gaussian, with mean and variance given by:

$ Y tilde cal(N)(a mu + b, a^2 sigma^2) $

The resulting Gaussian has:

- *Mean:* $mu_Y = a mu + b$
- *Variance:* $sigma_Y^2 = a^2 sigma^2$

This transformation is illustrated in @3a.

The graph on the lower right shows the density of the original random variable $X$, while the upper right graph represents the linear function $y = a_x + b$. The gray area in the upper left graph illustrates the resulting Gaussian distribution of $Y$.

This example is closely related to the state transition of the Kalman filter, where $X = x_(t-1)$ and $Y = x_t$, but without an additive noise variable. 

#figure(
  image("../images/3/3a.png", width: 60%),
  caption: [ Linear transformation of a Gaussian random variable],
) <3a>


==== Limitations of linear models

Unfortunately, state transitions and measurements are rarely linear in practical robotics applications.

For example, a robot moving with constant translational and rotational velocity typically follows a *circular trajectory*. Such motion cannot be described by linear state transitions.

This limitation, together with the assumption of unimodal beliefs, makes standard Kalman filters applicable only to the most trivial robotics problems.

==== Extended Kalman Filter (EKF)

The *Extended Kalman Filter (EKF)* relaxes one of the main assumptions of the standard Kalman filter: the linearity assumption.

Instead of assuming linear state transition and measurement models, the EKF allows them to be governed by nonlinear functions $g$ and $h$, respectively.

The nonlinear state transition model is:

$ x_t = g(u_t, x_(t-1)) + epsilon_t $

The nonlinear measurement model is:

$ z_t = h(x_t) + delta_t $

where:

- $g$ is the nonlinear state transition function.
- $h$ is the nonlinear measurement function.
- $epsilon_t$ represents the state transition noise.
- $delta_t$ represents the measurement noise.
- $u_t$ is the control input.
- $x_t$ is the current state.
- $z_t$ is the sensor measurement.

The EKF therefore extends the Kalman filter to systems whose state transitions and measurements are described by nonlinear functions.

==== Nonlinear Transformations and Gaussian Approximation

The nonlinear model of the Extended Kalman Filter (EKF) strictly generalizes the linear Gaussian model underlying standard Kalman filters.

The function $g$ replaces the matrices $A_t$ and $B_t$ in the state transition mode, while $h$ replaces the matrix $C_t$ in the measurement model.

However, with arbitrary nonlinear functions $g$ and $h$, the resulting belief is no longer necessarily Gaussian. In fact, performing the belief update exactly is usually impossible for nonlinear functions, and the Bayes filter does not possess a closed-form solution.

==== Effect of a Nonlinear Transformation

@3b illustrates the impact of applying a nonlinear transformation to a Gaussian random variable.

Consider a Gaussian random variable $X$ and a nonlinear function $g$. The resulting random variable is:

$ Y = g(X) $

The density of $Y$ is illustrated by the gray area in the upper-left graph of Figure.

Since this density cannot be computed in closed form, it is estimated using a sampling approach:

- Draw 500,000 samples according to the original probability distribution $p(x)$.
- Pass each sample through the nonlinear function $g$.
- Build a histogram over the range of possible values of $g$ to estimate the resulting probability density.


As illustrated in @3b, the resulting distribution of $Y$ is no longer Gaussian. The nonlinearities in $g$ distort the original density of $X$, potentially destroying its Gaussian shape.


#figure(
  image("../images/3/3b.png", width: 60%),
  caption: [Non-linear transformation of a Gaussian random variable]
) <3b>

==== Gaussian Approximation in the EKF

The *Extended Kalman Filter (EKF)* calculates a Gaussian approximation to the true belief.

In the non-linear case, as illustrated in the Figure, the dashed curve in the upper-left graph represents the Gaussian approximation to the actual density of the transformed random variable $Y$.

Accordingly, EKFs represent the belief $"bel"(x_t)$ at time $t$ using two parameters:

- *Mean* $mu_t$
- *Covariance* $Sigma_t$

Therefore, the EKF inherits the basic belief representation of the standard Kalman filter, but with an important difference: the Gaussian belief is now only an *approximation*, rather than an exact representation of the true posterior.

The goal of the EKF is consequently different from that of the standard Kalman filter:

- The standard Kalman filter computes the exact posterior belief through closed-form equations.
- The EKF aims to efficiently estimate the mean and covariance of the true posterior, approximating it with a Gaussian distribution.

However, since these statistics cannot be computed in closed form for arbitrary nonlinear functions, the EKF must introduce an additional approximation.

=== Linearization Via Taylor Expansion

The key idea underlying the EKF approximation is called *linearization*. It consists of approximating a nonlinear function with a linear function, allowing the EKF to preserve a Gaussian representation of the belief.

==== Linearization principle

@3.4  illustrates the basic concept. 

#figure(
  image("../images/3/3.4.png", width: 60%),
  caption: [Illustration of linearization applied by the EKF]
) <3.4>


Instead of passing a Gaussian distribution directly through a nonlinear function $g$, the EKF approximates $g$ with a linear function that is *tangent to $g$ at the mean* of the original Gaussian.

Projecting the Gaussian through this linear approximation produces another Gaussian distribution, as illustrated by the dashed curve in the upper-left graph in Figure.

The solid curve represents the Gaussian approximation obtained through a highly accurate Monte Carlo estimation. The mismatch between the two distributions indicates the approximation error introduced by linearizing $g$.

The Monte Carlo estimate is obtained by:
- Drawing 500,000 samples from the original Gaussian distribution.
- Passing these samples through the nonlinear function $g$.
- Computing the mean and covariance of the resulting samples.

The EKF, on the other hand, only requires determining the linear approximation and computing the parameters of the resulting Gaussian in closed form.

This is the main advantage of linearization: *computational efficiency*.

Once the nonlinear function has been linearized, the belief propagation mechanics of the EKF become equivalent to those of the standard Kalman filter.

The same technique is applied to the measurement function $h$. The EKF approximates $h$ with a linear function tangent to it at the predicted mean, thereby retaining the Gaussian nature of the posterior belief.

==== First-order Taylor expansion

There are several techniques for linearizing nonlinear functions. The EKF uses a method called *first-order Taylor expansion*.

Taylor expansion constructs a linear approximation of a function using its value and slope at a selected point.

For the nonlinear state transition function $g$, the slope is given by the partial derivative:

$ g'(u_t, x_(t-1)) := frac(partial g(u_t, x_(t-1)), partial x_(t-1)) $

Both the value of $g$ and its slope depend on the argument at which the function is evaluated.

A logical choice is the state considered most likely at the time of linearization. For a Gaussian distribution, the most likely state corresponds to its mean, $mu_(t-1)$.

Therefore, the function $g$ is approximated around $mu_(t-1)$, using the control input $u_t$:

$ g(u_t, x_(t-1)) approx g(u_t, mu_(t-1)) + underbrace(g'(u_t, mu_(t-1)), :=G_t)(x_(t-1) - mu_(t-1)) $

Defining the Jacobian matrix:

$ G_t := g'(u_t, mu_(t-1)) $

the linearized state transition function becomes:

$ g(u_t, x_(t-1)) approx g(u_t, mu_(t-1)) + G_t (x_(t-1) - mu_(t-1)) $

The first term represents the function evaluated at the mean, while the second term accounts for deviations from that mean using the local slope.

#definition[Jacobian matrix][The *Jacobian matrix* of a vector-valued function is a matrix of all first-order partial derivatives, representing the best linear approximation of the function near a given point.]

==== Linearized state transition probability

Using this linear approximation, the state transition probability can be represented as a Gaussian:

$
p(x_t | u_t, x_(t-1)) approx 
frac(1, sqrt(det(2 pi R_t))) \ exp(
-1/2
[ x_t - g(u_t, mu_(t-1)) - G_t(x_(t-1) - mu_(t-1)) ]^T
R_t^(-1)
[ x_t - g(u_t, mu_(t-1)) - G_t(x_(t-1) - mu_(t-1)) ]
)
$

The matrix $G_t$ is of size $n times n$, where $n$ is the dimension of the state space.

This matrix is called the *Jacobian* of the state transition function. Its value depends on the control input $u_t$ and the previous mean $mu_(t-1)$, meaning that it generally changes at each time step.

==== Linearization of the measurement function

The EKF applies the same linearization technique to the nonlinear measurement function $h$.

In this case, the Taylor expansion is developed around $overline(mu)_t$, the predicted mean, which represents the state considered most likely by the robot when linearizing the measurement function.

The linear approximation is:

$ h(x_t) approx h(overline(mu)_t) + h'(overline(mu)_t)(x_t - overline(mu)_t) $

where the derivative is:

$ h'(x_t) = frac(partial h(x_t), partial x_t) $

Defining the measurement Jacobian:

$ H_t := h'(overline(mu)_t) $

the linearized measurement function becomes:

$ h(x_t) approx h(overline(mu)_t) + H_t(x_t - overline(mu)_t) $

The corresponding measurement probability can therefore be represented as a Gaussian:

$
p(z_t | x_t) approx
frac(1, sqrt(det(2 pi Q_t))) exp(
-1/2
[ z_t - h(overline(mu)_t) - H_t(x_t - overline(mu)_t) ]^T
Q_t^(-1)
[ z_t - h(overline(mu)_t) - H_t(x_t - overline(mu)_t) ]
)
$

Here, $H_t$ is the Jacobian of the measurement function, evaluated at the predicted mean $overline(mu)_t$.

=== Extended Kalman Filter algorithm

Once the state transition and measurement functions have been linearized, the EKF follows the same structure as the standard Kalman filter.

The algorithm alternates between two steps:

- *Prediction:* the nonlinear state transition function $g$ is used to predict the mean, while its Jacobian $G_t$ is used to propagate the covariance.
- *Measurement update:* the measurement Jacobian $H_t$ is used to calculate the Kalman gain and update the mean and covariance using the nonlinear measurement function $h$.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The extended Kalman filter algorithm],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
  #align(left)[
  + *Algorithm Extended_Kalman_filter*($mu_(t-1), Sigma_(t-1), u_t, z_t$):
  + $quad overline(mu)_t = g(u_t, mu_(t-1))$
  + $quad overline(Sigma)_t = G_t Sigma_(t-1) G_t^T + R_t$
  + $quad K_t = overline(Sigma)_t H_t^T (H_t overline(Sigma)_t H_t^T + Q_t)^(-1)$
  + $quad mu_t = overline(mu)_t + K_t (z_t - h(overline(mu)_t))$
  + $quad Sigma_t = (I - K_t H_t) overline(Sigma)_t$
  + *return* $mu_t, Sigma_t$]
  ]
]


==== Linearization of the motion model

Since the motion model $g$ is nonlinear, the covariance cannot be directly propagated using the original function. Instead, the EKF uses a first-order Taylor approximation around the previous state estimate.

The Jacobian of the motion model is:

$
G_t = (partial g(u_t, mu))/(partial mu)|_(mu=mu_(t-1))
$

It describes how small variations in the previous state affect the predicted state.

==== Covariance propagation

$
overline(Sigma)_t =
G_t Sigma_(t-1) G_t^T + R_t
$

The covariance is propagated through the linearized motion model:

- $G_t Sigma_(t-1) G_t^T$ transforms the previous state uncertainty into the predicted state uncertainty.
- $R_t$ adds the uncertainty introduced by the motion model.

The Jacobian appears on both sides of the covariance matrix to correctly propagate uncertainty through the linear transformation.

==== Linearization of the measurement model

Since the measurement model $h$ is also nonlinear, the EKF computes its Jacobian around the predicted state estimate:

$
H_t = (partial h(mu))/(partial mu)|_(mu=overline(mu)_t)
$

It describes how variations in the predicted state affect the expected measurement.

==== Kalman Gain

The Kalman Gain is computed as:

$
K_t =
overline(Sigma)_t H_t^T
(H_t overline(Sigma)_t H_t^T + Q_t)^(-1)
$

The term inside the inverse is the innovation covariance:

$
S_t = H_t overline(Sigma)_t H_t^T + Q_t
$

It combines the uncertainty of the predicted measurement with the measurement noise.

The Kalman Gain determines how much the new measurement should influence the prediction:

- High prediction uncertainty increases the reliance on the measurement.
- High measurement noise decreases the reliance on the measurement, making the filter trust the prediction more.

==== State correction: the innovation

The predicted measurement is obtained by applying the nonlinear measurement model to the predicted state:

$
overline(z)_t = h(overline(mu)_t)
$

The innovation (or measurement residual) is the difference between the actual and predicted measurements:

$
z_t - h(overline(mu)_t)
$

The state estimate is then corrected:

$
mu_t = overline(mu)_t +
K_t (z_t - h(overline(mu)_t))
$

The Kalman Gain scales the innovation and determines how strongly it corrects the predicted state.

==== Covariance update

After incorporating the measurement, the state uncertainty is reduced:

$
Sigma_t = (I-K_t H_t) overline(Sigma)_t
$

This update accounts for the information provided by the new measurement, reducing the uncertainty associated with the state estimate.

A numerically more robust alternative is the Joseph form:

$
Sigma_t =
(I-K_t H_t) overline(Sigma)_t (I-K_t H_t)^T
+ K_t Q_t K_t^T
$

The Joseph form is generally preferred in numerical implementations because it better preserves the symmetry and positive semidefiniteness of the covariance matrix.

#note[
The EKF makes nonlinear state transitions and measurements manageable by locally approximating them with linear functions using first-order Taylor expansion. The resulting Gaussian belief is an approximation of the true belief, and its accuracy depends on how well the local linearization represents the original nonlinear functions.
]

==== DIfferences between the Kalman Filter and the Extended Kalman Filter

In many ways the EKF is similar to the standard Kalman filter algorithm.

The most important differences concern the state prediction and measurement prediction steps.

The following table summarizes the differences between the two algorithms:

#text(size: 9pt)[
#table(
  columns: (1fr, 1fr, 1fr),
  align: (left, center, center),
  stroke: none,
  inset: 4pt,
  table.hline(),
  table.header(
    [*Operation*],
    [*Kalman filter*],
    [*EKF*],
  ),
  table.hline(),
  [State prediction (line 2)],
  [$A_t mu_(t-1) + B_t u_t$],
  [$g(u_t, mu_(t-1))$],
  [Measurement prediction (line 5)],
  [$C_t overline(mu)_t$],
  [$h(overline(mu)_t)$],
  table.hline()
)
]

The main difference is that the linear predictions used by the standard Kalman filter are replaced by their nonlinear generalizations in the EKF.

Moreover, the EKF uses the Jacobian matrices $G_t$ and $H_t$ instead of the corresponding linear system matrices $A_t$, $B_t$, and $C_t$:

- The Jacobian $G_t$ corresponds to the state transition matrices $A_t$ and $B_t$.
- The Jacobian $H_t$ corresponds to the measurement matrix $C_t$.

Therefore, the EKF preserves the general structure of the Kalman filter while extending it to nonlinear state transition and measurement models through local linearization.

=== Practical Considerations

The Extended Kalman Filter (EKF) is one of the most widely used tools for state estimation in robotics, primarily because of its simplicity and computational efficiency. However, its practical performance depends on the quality of the linear approximations used to model nonlinear state transitions and measurements.

==== Computational efficiency

As with the standard Kalman filter, each EKF update requires approximately:

$ O(k^(2.4) + n^2) $

where:
- $k$ is the dimension of the measurement vector $z_t$.
- $n$ is the dimension of the state vector $x_t$.
Other estimation algorithms, such as the particle filter discussed later, may require computational time that grows exponentially with the state dimension $n$.

The computational efficiency of the EKF comes largely from representing the robot's belief using a multivariate Gaussian distribution. Since a Gaussian is unimodal, it describes a single state estimate together with its uncertainty, typically represented by a covariance ellipse.

In many practical problems, Gaussian distributions provide robust state estimators. Kalman filters have even been successfully applied to state spaces with 1,000 dimensions or more. Similarly, EKFs have been used successfully in several state estimation problems, including applications that violate some of their underlying assumptions.

==== Factors affecting linearization accuracy

A fundamental limitation of the EKF is that it approximates nonlinear state transitions and measurement functions using first-order Taylor expansions.

As discussed previously, this linearization is performed around the current estimated mean. However, a nonlinear function does not generally preserve Gaussian distributions. Consequently, the Gaussian obtained by applying the EKF approximation may differ from the actual probability distribution.

The accuracy of this approximation depends mainly on two factors:
- State uncertainty: how spread out the Gaussian belief is around its mean.
- Local nonlinearity: how strongly the function deviates from a linear function in the region covered by the Gaussian.
These two factors determine how well a first-order Taylor expansion can approximate the behavior of the original nonlinear function.

=====  Effect of uncertainty
@3.5 illustrates how the uncertainty of the input Gaussian affects the quality of the EKF approximation.

Consider two Gaussian random variables passed through the same nonlinear function $g$. Both Gaussians have the same mean, but different variances:
- In @3.5 (a), the Gaussian has higher uncertainty and is therefore more spread out.
- In @3.5 (b), the Gaussian has lower uncertainty and is more concentrated around its mean.
Since the Taylor expansion is computed around the mean, both Gaussians are approximated using the same linearization of $g$.

#figure(
  image("../images/3/3.5.png", width: 50%),
  caption: [Dependency of approximation quality on uncertainty. Both Gaussians (lower right) have the same mean and are passed through the same nonlinear function (upper right).]
) <3.5>

The gray areas in the upper-left graphs represent the resulting probability densities, computed using Monte Carlo estimation. The solid curves show the Gaussian distributions extracted from these densities, while the dashed curves represent the Gaussian approximations generated by the EKF linearization.

The comparison shows that the wider Gaussian produces a significantly more distorted probability density than the narrower one. This happens because a Gaussian with higher variance covers a larger region of the nonlinear function, where the linear approximation may no longer be sufficiently accurate.

Consequently, the EKF approximation becomes less accurate as uncertainty increases. In particular, higher uncertainty typically leads to larger errors in the estimated mean and covariance of the resulting random variable.

This explains why EKF-based estimation generally performs better when the robot's state estimate is sufficiently precise.

===== 2. Effect of local nonlinearity

The second factor affecting the quality of the linear Gaussian approximation is the local nonlinearity of the function $g$, as illustrated in @3.6:

#figure(
  image("../images/3/3.6.png", width: 55%),
  caption: [Dependence of approximation quality on local nonlinearity. Both Gaussians (lower right in each panel) have the same covariance and are passed through the same function (upper right).]
) <3.6>

Consider two Gaussian random variables with the same variance, passed through the same nonlinear function. Unlike the previous example, the uncertainty is identical in both cases, but the means are located in different regions of the function:
- In @3.6 (a), the mean of the Gaussian lies in a region where the function $g$ is highly nonlinear.
- In @3.6 (b) the mean lies in a region where the function is approximately linear.
Since the EKF linearizes the function around the mean, the quality of the approximation depends on the behavior of the function in the region surrounding that point.

The mismatch between the accurate Monte Carlo estimate (solid curve) and the Gaussian generated by the EKF linearization (dashed curve) shows that stronger local nonlinearities produce larger approximation errors.

In particular, when the function is strongly nonlinear around the estimated mean, the EKF Gaussian may significantly underestimate the spread of the resulting probability density.

Therefore, even when the state uncertainty is relatively small, the EKF can produce inaccurate estimates if the function is sufficiently nonlinear in the region of interest.

==== Multimodal beliefs and mixtures of Gaussians

Another important limitation of the EKF arises when the robot must maintain multiple distinct hypotheses about its state.

For example, a robot may have two possible hypotheses about its location. In this situation, representing both hypotheses with a single Gaussian can be problematic: the arithmetic mean of the two locations might not correspond to any plausible robot position.

This is particularly relevant in localization problems, where the available sensor measurements may be compatible with multiple different locations.

Such situations require multimodal representations of the posterior belief, capable of describing several distinct hypotheses simultaneously.

However, a standard EKF is incapable of representing multimodal beliefs because it approximates the posterior using a single Gaussian distribution. A single Gaussian can describe only one mode, regardless of how many distinct hypotheses are present in the actual belief.

A common extension is to represent the posterior using a mixture of Gaussians, also called a sum of Gaussians.

A Gaussian mixture is obtained by combining multiple Gaussian components, each representing a different hypothesis about the robot's state. It can be expressed as:

$ 
"bel"(x_t) = 1/(sum_l psi_(t,l))
sum_l psi_(t,l)
frac(1, sqrt(det(2 pi Sigma_(t,l))))
exp(
-1/2
(x_t - mu_(t,l))^T
Sigma_(t,l)^(-1)
(x_t - mu_(t,l))
)
$

where:
- $psi_(t,l)$ is the mixture weight associated with the $l$-th Gaussian component.
- $psi_(t,l) >= 0$, and the weights describe the relative contribution of each component to the overall belief.
- $mu_(t,l)$ is the mean of the $l$-th Gaussian component.
- $Sigma_(t,l)$ is its covariance matrix.
The mixture weights are estimated from the likelihoods of the observations conditioned on the corresponding Gaussian components. Thus, hypotheses that better explain the observations can receive higher weights.

EKFs that use such mixture representations are called Multi-Hypothesis Extended Kalman Filters (MHEKF). Unlike a standard EKF, they can maintain several possible state estimates simultaneously, with each Gaussian component representing a different hypothesis.

==== Summary

The EKF approximates the posterior belief using a Gaussian distribution whose mean and covariance are updated through linearizations of the nonlinear state transition and measurement functions.

Its accuracy mainly depends on two factors:
- State uncertainty: the wider the Gaussian belief, the larger the region of the nonlinear function that must be approximated by a single linearization. This generally increases the approximation error.
- Local nonlinearity: the more nonlinear the function is around the estimated mean, the less accurate the first-order Taylor approximation becomes.
Therefore, EKFs are most reliable when the state uncertainty is relatively small and the nonlinear functions behave approximately linearly around the estimated mean.

A further limitation is that a single Gaussian cannot represent multiple distinct hypotheses. When the posterior belief is multimodal, a mixture of Gaussians can be used instead, as in Multi-Hypothesis Extended Kalman Filters.

#note[
The EKF represents the robot's belief using a single Gaussian distribution. Its approximation is most reliable when the state uncertainty is small and the nonlinear functions are approximately linear around the estimated mean. When multiple distinct hypotheses must be maintained, a mixture of Gaussians provides a more suitable representation.
]

== Unscented Kalman Filter

The Extended Kalman Filter (EKF) uses a first-order Taylor series expansion to linearize nonlinear transformations. However, alternative approaches can provide more accurate approximations:

- *Moment Matching:* Preserves the true mean and covariance of the transformed distribution. The resulting filter is called the *Assumed Density Filter (ADF)*.
- *Unscented Kalman Filter (UKF):* Performs stochastic linearization using weighted statistical linear regression and a set of carefully selected sample points called *sigma points*.

The UKF often provides more accurate results than the EKF for nonlinear transformations. We discuss its algorithm without mathematical derivation.

=== Linearization via the Unscented Transfor

 @3.7:

#figure(
  image("../images/3/3.7.png", width: 60%),
  caption: [ Illustration of linearization applied by the UKF. The filter first extracts 2n +1 weighted sigma points from the n-dimensional Gaussian (n =1 in this example).]
) <3.7>

illustrates the linearization applied by the UKF, called the unscented transform.

The *Unscented Transform (UT)* is the linearization method used by the Unscented Kalman Filter (UKF). Unlike the EKF, which approximates nonlinear functions using a Taylor series expansion, the UKF propagates a set of carefully selected sample points, called *sigma points*, through the nonlinear function.

==== Sigma points

For an $n$-dimensional Gaussian distribution with mean $mu$ and covariance $Sigma$, the UKF deterministically extracts $2n+1$ sigma points:

$ X^[0] = mu $

$ X^[i] = mu + sqrt(n + lambda (sqrt(Sigma)))_i quad "for " i=1,...,n $

$ X^[i] = mu - sqrt(n + lambda (sqrt(Sigma)))_(i-n) quad "for " i=n+1,...,2n $ 

The sigma points are distributed symmetrically around the mean, along the principal directions of the covariance.

The scaling parameter is:

$ lambda = alpha^2 (n + kappa) - n $

where $alpha$ and $kappa$ control the spread of the sigma points.

Each sigma point has two associated weights: one for computing the mean and another for computing the covariance.

$ w_m^[0] = lambda / (n + lambda) $

$ w_c^[0] = lambda / (n + lambda) + (1 - alpha^2 + beta) $

$ w_m^[i] = w_c^[i] = 1 / (2(n + lambda)) quad "for" i=1,...,2n $

The parameter $beta$ incorporates prior knowledge about the underlying distribution. For a Gaussian distribution, the optimal choice is $beta=2$.

==== Propagating sigma points

The sigma points are passed through the nonlinear function $g$:

$ Y^[i] = g(X^[i]) $

The transformed Gaussian is then approximated by computing the weighted mean and covariance:

$ mu' = sum_(i=0)^(2n) w_m^[i] Y^[i] $

$ Sigma' = sum_(i=0)^(2n) w_c^[i] (Y^[i] - mu')(Y^[i] - mu')^T $

This process captures how the nonlinear function changes the shape of the original Gaussian.

@3.8 illustrates the dependency of the unscented transform on the
uncertainty of the original Gaussian. For comparison, the results using the
EKF Taylor series expansion are plotted alongside the UKF results.


#figure(
  image("../images/3/3.8.png", width: 60%),
  caption: [Linearization results for the UKF depending on the uncertainty of the
original Gaussian.]
) <3.8>

@3.9 shows an additional comparison between UKF and EKF approximation, here in dependency of the local nonlinearity of the function g. 

#figure(
  image("../images/3/3.9.png", width: 60%),
  caption: [Linearization results for the UKF depending on the mean of the original Gaussian.]
) <3.9>

As can be seen, the unscented transform is more accurate than the first order
Taylor series expansion applied by the EKF. In fact, it can be shown that the
unscented transform is accurate in the first two terms of the Taylor expansion, while the EKF captures only the first order term. 

Unlike the EKF, which uses a first-order Taylor approximation, the unscented transform captures the first two terms of the Taylor expansion and generally provides more accurate estimates.

#note[It should be noted, however, that both the EKF and the UKF can be modified to capture higher order terms.]

=== The UKF Algorithm

The UKF follows the same prediction and correction structure as the EKF, but replaces Jacobian-based linearization with the unscented transform.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The Unscented Kalman Filter],
)[
  #set text(font: "New Computer Modern", size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 3pt,
  )[
    #align(left)[   
    + *Algorithm: Unscented_Kalman_filter*($mu_(t-1), Sigma_(t-1), u_t, z_t$):
    + $quad X_(t-1) = (mu_(t-1), mu_(t-1) + gamma sqrt(Sigma_(t-1)), mu_(t-1) - gamma sqrt(Sigma_(t-1))) $
    + $quad overline(X)_t^[i] = g(u_t, X_(t-1)^[i]) $
    + $quad overline(mu)_t = sum_(i=0)^(2n) w_m^[i] overline(X)_t^[i] $
    + $quad overline(Sigma)_t = sum_(i=0)^(2n) w_c^[i] (overline(X)_t^[i] - overline(mu)_t)(overline(X)_t^[i] - overline(mu)_t)^T + R_t $
    + $quad (overline(mu)_t, overline(Sigma)_t)$.
      $quad overline(Z)_t^[i] = h(overline(X)_t^[i]) $
      $quad hat(z)_t = sum_(i=0)^(2n) w_m^[i] overline(Z)_t^[i] $
    + $quad S_t = sum_(i=0)^(2n) w_c^[i] (overline(Z)_t^[i] - hat(z)_t)(overline(Z)_t^[i] - hat(z)_t)^T + Q_t $
    + $quad Sigma_(x,z)_t = sum_(i=0)^(2n) w_c^[i] (overline(X)_t^[i] - overline(mu)_t)(overline(Z)_t^[i] - hat(z)_t)^T $
    + $quad K_t = Sigma_(x,z)_t S_t^(-1) $
    + $quad mu_t = overline(mu)_t + K_t(z_t - hat(z)_t) $
    + $quad Sigma_t = overline(Sigma)_t - K_t S_t K_t^T $
    + *Return* $(mu_t, Sigma_t)$.]
  ]
]

==== Prediction step

1. *Generate sigma points* from the previous belief $(mu_(t-1), Sigma_(t-1))$:

   $ X_(t-1) = (mu_(t-1), mu_(t-1) + gamma sqrt(Sigma_(t-1)), mu_(t-1) - gamma sqrt(Sigma_(t-1))) $

   where $gamma = sqrt(n + lambda)$.

2. *Propagate sigma points* through the motion model:

   $ overline(X)_t^[i] = g(u_t, X_(t-1)^[i]) $

3. *Compute predicted mean and covariance:*

   $ overline(mu)_t = sum_(i=0)^(2n) w_m^[i] overline(X)_t^[i] $

   $ overline(Sigma)_t = sum_(i=0)^(2n) w_c^[i] (overline(X)_t^[i] - overline(mu)_t)(overline(X)_t^[i] - overline(mu)_t)^T + R_t $

   where $R_t$ represents additive prediction noise.

==== Measurement update

4. *Generate a new set of sigma points* from the predicted Gaussian $(overline(mu)_t, overline(Sigma)_t)$.

5. *Predict observations* by propagating the sigma points through the measurement model:

   $ overline(Z)_t^[i] = h(overline(X)_t^[i]) $

6. *Compute predicted observation and covariance:*

   $ hat(z)_t = sum_(i=0)^(2n) w_m^[i] overline(Z)_t^[i] $

   $ S_t = sum_(i=0)^(2n) w_c^[i] (overline(Z)_t^[i] - hat(z)_t)(overline(Z)_t^[i] - hat(z)_t)^T + Q_t $

   where $Q_t$ is the measurement noise covariance.

7. *Compute state-observation cross-covariance:*

   $ Sigma_(x,z)_t = sum_(i=0)^(2n) w_c^[i] (overline(X)_t^[i] - overline(mu)_t)(overline(Z)_t^[i] - hat(z)_t)^T $

8. *Compute Kalman gain:*

   $ K_t = Sigma_(x,z)_t S_t^(-1) $

9. *Update state estimate and covariance:*

   $ mu_t = overline(mu)_t + K_t(z_t - hat(z)_t) $

   $ Sigma_t = overline(Sigma)_t - K_t S_t K_t^T $

The algorithm returns the updated belief $(mu_t, Sigma_t)$.

=== Practical Considerations

- *Computational complexity:* The UKF has the same asymptotic complexity as the EKF, although it is generally slightly slower due to sigma point propagation.
- *Linear systems:* For purely linear systems, the UKF produces the same estimates as the standard Kalman filter.
- *Nonlinear systems:* The UKF generally provides equal or better results than the EKF, depending on the degree of nonlinearity and prior uncertainty.
- *Derivative-free:* Unlike the EKF, the UKF does not require Jacobian computation, making it useful when derivatives are difficult to obtain.
- *Gaussian assumption:* The UKF works efficiently when the belief is approximately Gaussian, but can perform poorly for highly non-Gaussian distributions.

#note[
The UKF uses deterministic sigma points, whereas particle filters use randomly sampled particles. The UKF is more efficient for approximately Gaussian beliefs, while particle filters are more flexible when representing complex, non-Gaussian distributions.
]


== Information Filter

The *Information Filter (IF)* is the dual of the Kalman Filter (KF). Like the KF and its nonlinear extensions, the Extended Kalman Filter (EKF) and the Unscented Kalman Filter (UKF), the standard Information Filter represents the robot's belief by a Gaussian distribution.

Consequently, the standard Information Filter relies on the same assumptions as the Kalman Filter. The main difference between the two algorithms is how the Gaussian belief is represented.

- *Kalman Filter:* represents a Gaussian using its *moments*: the mean $mu$ and covariance matrix $Sigma$.
- *Information Filter:* represents a Gaussian using its *canonical parameters*: the information vector $xi$ and information matrix $Omega$.

The two parameterizations are related by:

$
Omega = Sigma^(-1)
$

$
xi = Sigma^(-1) mu
$

Conversely, the moments can be recovered from the canonical parameters:

$
Sigma = Omega^(-1)
$

$
mu = Omega^(-1) xi
$

This difference in parameterization leads to different update equations. Operations that are computationally expensive in one parameterization can be simpler in the other, and vice versa. In particular, the Information Filter has an additive measurement update, whereas its prediction step involves matrix inversions.

The moment and canonical parameterizations are therefore dual representations of a Gaussian, just as the Kalman Filter and Information Filter are dual filtering algorithms.

#note[
The main distinction is the representation of uncertainty:

- The KF represents the belief using an estimate and its uncertainty, $mu$ and $Sigma$.
- The IF represents the belief using information and precision, $xi$ and $Omega$.
]

=== Canonical Parameterization

The *canonical parameterization* of a multivariate Gaussian is defined by an information matrix $Omega$ and an information vector $xi$.

The information matrix is the inverse of the covariance matrix:

$
Omega = Sigma^(-1)
$

It is also called the *precision matrix*. The information vector is defined as:

$
xi = Sigma^(-1) mu
$

Together, $Omega$ and $xi$ completely determine a non-degenerate Gaussian distribution. The original mean and covariance can be recovered as:

$
Sigma = Omega^(-1)
$

$
mu = Omega^(-1) xi
$

==== Derivation of the Canonical Parameterization

The canonical form can be derived by expanding the exponent of the multivariate Gaussian distribution. Recall that:

$
p(x) = 1/sqrt(det(2 pi Sigma))
exp(-1/2 (x-mu)^T Sigma^(-1) (x-mu))
$

Expanding the quadratic term gives:

$
(x-mu)^T Sigma^(-1) (x-mu)
$
$
= x^T Sigma^(-1) x
- 2 x^T Sigma^(-1) mu
+ mu^T Sigma^(-1) mu
$

Substituting this expansion into the Gaussian density:

$
p(x) = 1/sqrt(det(2 pi Sigma))
exp(
-1/2 x^T Sigma^(-1) x
+ x^T Sigma^(-1) mu
- 1/2 mu^T Sigma^(-1) mu
)
$

We can separate the terms that depend on $x$ from those that do not:

$
p(x) =
1/sqrt(det(2 pi Sigma))
exp(-1/2 mu^T Sigma^(-1) mu)
$
$
times exp(
-1/2 x^T Sigma^(-1) x
+ x^T Sigma^(-1) mu
)
$

The first factor is independent of $x$, so it can be absorbed into the normalization constant $eta$. Therefore:

$
p(x) = eta exp(
-1/2 x^T Sigma^(-1) x
+ x^T Sigma^(-1) mu
)
$

Using the canonical parameters $Omega = Sigma^(-1)$ and $xi = Sigma^(-1) mu$, we obtain:

$
p(x) = eta exp(-1/2 x^T Omega x + x^T xi)
$

==== Negative Logarithm and Mahalanobis Distance

The canonical parameterization is useful because the negative logarithm of a Gaussian is a quadratic function of $x$.

Taking the negative logarithm of the canonical form gives:

$
-log p(x) = "const". + 1/2 x^T Omega x - x^T xi
$

Here, `const.` is independent of $x$. The expression contains:

- A quadratic term, $1/2 x^T Omega x$, determined by the information matrix $Omega$.
- A linear term, $-x^T xi$, determined by the information vector $xi$.

For a non-degenerate Gaussian, the covariance matrix is positive definite, and therefore its inverse $Omega$ is also positive definite. The negative log-density is consequently a strictly convex quadratic function.

Its minimum occurs at the mean of the Gaussian. Differentiating with respect to $x$ and setting the result to zero:

$
(partial [-log p(x)])/(partial x) = 0
$

$
Omega x - xi = 0
$

Solving for $x$:

$
x = Omega^(-1) xi = mu
$

Thus, the minimum of the negative log-density is located at the Gaussian mean.

The matrix $Omega$ determines how quickly the quadratic function increases along different directions of the state space. A quadratic distance weighted by a positive-definite matrix is called the *Mahalanobis distance*.

The squared Mahalanobis distance from the mean is:

$
d_M^2(x, mu) = (x-mu)^T Omega (x-mu)
$

Unlike ordinary Euclidean distance, the Mahalanobis distance accounts for the variances of the individual dimensions and their correlations.

=== Information Filter Models

The Information Filter uses the same linear Gaussian state-transition and measurement models as the standard Kalman Filter.

The state transition is described by:

$
x_t = A_t x_(t-1) + B_t u_t + epsilon_t
$

The measurement model is:

$
z_t = C_t x_t + delta_t
$

where:

- $A_t$ is the state-transition matrix.
- $B_t$ is the control-input matrix.
- $u_t$ is the control vector.
- $C_t$ is the measurement matrix.
- $epsilon_t$ is the process noise.
- $delta_t$ is the measurement noise.

The noise variables are assumed to be zero-mean Gaussian variables:

$
epsilon_t ~ cal(N)(0, R_t)
$

$
delta_t ~ cal(N)(0, Q_t)
$

Here, $R_t$ is the process-noise covariance matrix, while $Q_t$ is the measurement-noise covariance matrix.

=== Information Filter Algorithm

The Information Filter takes as input the belief at time $t-1$, represented by its canonical parameters $xi_(t-1)$ and $Omega_(t-1)$. It also receives the control input $u_t$ and the new measurement $z_t$.

The algorithm returns the updated information vector $xi_t$ and information matrix $Omega_t$, which describe the belief at time $t$.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The Information Filter],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm Information_filter*($xi_(t-1), Omega_(t-1), u_t, z_t$):
      + $quad overline(Omega)_t =
        (A_t Omega_(t-1)^(-1) A_t^T + R_t)^(-1)
        $
      + $quad  overline(xi)_t =
        overline(Omega)_t
        (A_t Omega_(t-1)^(-1) xi_(t-1) + B_t u_t)
        $
      + $quad  Omega_t =
        overline(Omega)_t + C_t^T Q_t^(-1) C_t
        $
      + $quad  xi_t =
        overline(xi)_t + C_t^T Q_t^(-1) z_t
        $
      + $bold("return") \; xi_t, Omega_t
        $
    ]
]
]

As in the Kalman Filter, the update consists of two phases: a *prediction step* and a *measurement update step*.

==== Prediction Step

The prediction step incorporates the control input $u_t$ and propagates the previous belief through the state-transition model. It accounts for process noise and produces the predicted canonical parameters, denoted by $overline(xi)_t$ and $overline(Omega)_t$.

The predicted information matrix is:

$
overline(Omega)_t =
(A_t Omega_(t-1)^(-1) A_t^T + R_t)^(-1)
$

The predicted information vector is:

$
overline(xi)_t =
overline(Omega)_t
(A_t Omega_(t-1)^(-1) xi_(t-1) + B_t u_t)
$

The predicted parameters describe the Gaussian belief over $x_t$ after incorporating the control input, but *before incorporating the new measurement* $z_t$.

==== Measurement Update

The measurement update incorporates the new sensor observation $z_t$ into the predicted belief.

The measurement contributes the information matrix $C_t^T Q_t^(-1) C_t$. Since information matrices combine additively, the updated information matrix is:

$
Omega_t =
overline(Omega)_t + C_t^T Q_t^(-1) C_t
$

The corresponding contribution to the information vector is $C_t^T Q_t^(-1) z_t$, giving:

$
xi_t =
overline(xi)_t + C_t^T Q_t^(-1) z_t
$

The updated parameters $xi_t$ and $Omega_t$ therefore describe the belief after incorporating both the control input and the new measurement.


=== Computational Complexity

The prediction and measurement update steps can have very different computational costs, especially when the state space has many dimensions.

==== Information Filter

The prediction step involves matrix inversions of size $n times n$, where $n$ is the dimension of the state space. In the complexity estimate used in the source text, these inversions require approximately:

$
O(n^(2.4))
$

In contrast, the measurement update is additive and requires at most:

$
O(n^2)
$

The measurement update can be even more efficient when measurements provide information about only a subset of the state variables.

==== Comparison with the Kalman Filter

The computational roles of the two filters are reversed:

- *Kalman Filter:* the prediction step is additive and computationally efficient, whereas the measurement update requires matrix inversion.
- *Information Filter:* the prediction step involves matrix inversions, whereas the measurement update is additive and computationally efficient.

According to the complexity estimates in the source text, the Kalman Filter measurement update has a worst-case complexity of approximately $O(n^(2.4))$, while the Information Filter measurement update requires at most $O(n^2)$.

#note[
The computational advantage depends on the structure of the problem.

For example, if measurements affect only a subset of the state variables, the Information Filter can perform efficient measurement updates because the information contributed by the measurements is added directly to the existing information parameters.

Conversely, when the prediction step is simpler than the measurement update, the standard Kalman Filter may be more advantageous.
]

This illustrates the *dual nature* of the Kalman Filter and the Information Filter: operations that are computationally expensive in one parameterization can become computationally efficient in the other.


== Extended Information Filter

The *Extended Information Filter (EIF)* extends the Information Filter to nonlinear state-transition and measurement models.

As in the EKF, nonlinear functions are handled through local linearization using Jacobian matrices.

The EIF prediction and measurement update equations are largely analogous to those of the standard Information Filter. However, the linear model matrices $A_t$, $B_t$, and $C_t$ are replaced by nonlinear functions and their corresponding Jacobians.

=== Nonlinear Models

The EIF assumes the following nonlinear state-transition and measurement models:

*State transition model:*

$
x_t = g(u_t, x_(t-1)) + epsilon_t
$

*Measurement model:*

$
z_t = h(x_t) + delta_t
$

where:

- $g$ is the nonlinear state-transition function.
- $h$ is the nonlinear measurement function.
- $u_t$ is the control input.
- $epsilon_t$ is the zero-mean process noise, with covariance $R_t$.
- $delta_t$ is the zero-mean measurement noise, with covariance $Q_t$.

The nonlinear functions are linearized using their Jacobian matrices:

- $G_t$: Jacobian of the state-transition function $g$.
- $H_t$: Jacobian of the measurement function $h$.

=== Extended information Filter Algorithm
The extended information filter takes as input the previous belief represented by its canonical parameters $xi_(t-1)$ and $Omega_(t-1)$, the control input $u_t$, and the new measurement $z_t$.
The algorithm returns the updated canonical parameters $xi_t$ and $Omega_t$, which describe the belief at time $t$.


#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The Extended Information Filter],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
    + *Algorithm Extended_information_filter*($xi_(t-1), Omega_(t-1), u_t, z_t$)
    + $ quad mu_(t-1) = Omega_(t-1)^(-1) xi_(t-1)$
    + $ quad overline(Omega)_t =
      (G_t Omega_(t-1)^(-1) G_t^T + R_t)^(-1)$
    + $ quad overline(xi)_t =
      overline(Omega)_t g(u_t, mu_(t-1))$
    + $ quad overline(mu)_t = g(u_t, mu_(t-1))$
    + $ quad Omega_t =
      overline(Omega)_t + H_t^T Q_t^(-1) H_t$
    + $ quad xi_t =
      overline(xi)_t +
      H_t^T Q_t^(-1)
      (z_t - h(overline(mu)_t) + H_t overline(mu)_t)$
    + $
      bold("return") \; xi_t, Omega_t$]
  ]
]

==== State Estimate Recovery

Unlike the standard linear Information Filter, the EIF requires an explicit state estimate to evaluate its nonlinear functions and their Jacobians.

This is necessary because both $g$ and $h$ require a state estimate as input.

The state estimate is recovered from the previous canonical parameters:

$
mu_(t-1) = Omega_(t-1)^(-1) xi_(t-1)
$

This operation converts the information representation back into the moments representation, allowing the nonlinear functions to be evaluated.

The predicted state estimate is then obtained by applying the nonlinear motion model:

$
overline(mu)_t = g(u_t, mu_(t-1))
$

The Jacobians are evaluated around the corresponding state estimates:

$
G_t = (partial g(u_t,x))/(partial x)
|_(x=mu_(t-1))
$

$
H_t = (partial h(x))/(partial x)
|_(x=overline(mu)_t)
$

The need to recover the state estimate may seem contrary to the objective of representing the belief using canonical parameters. This issue becomes particularly relevant when applying the EIF to robotic mapping.

==== Prediction Step

The prediction step propagates the previous belief through the nonlinear motion model.

First, the predicted information matrix is computed:

$
overline(Omega)_t =
(G_t Omega_(t-1)^(-1) G_t^T + R_t)^(-1)
$

The predicted information vector is:

$
overline(xi)_t =
overline(Omega)_t g(u_t, mu_(t-1))
$

These parameters describe the predicted Gaussian belief before incorporating the new measurement.

==== Measurement Update

The measurement update incorporates the new observation $z_t$ using the linearized measurement model.

The updated information matrix is:

$
Omega_t =
overline(Omega)_t + H_t^T Q_t^(-1) H_t
$

The updated information vector is:

$
xi_t =
overline(xi)_t +
H_t^T Q_t^(-1)
(z_t - h(overline(mu)_t) + H_t overline(mu)_t)
$

The expression:

$
z_t - h(overline(mu)_t) + H_t overline(mu)_t
$

is the corrected measurement term resulting from the linearization of the nonlinear measurement function around the predicted state estimate.


=== Practical Considerations of the Extended Information Filter
The Extended Information Filter (EIF) is a nonlinear extension of the Information Filter, similar to how the Extended Kalman Filter (EKF) extends the Kalman Filter.

Limitations of the EIF include the need to recover a state estimate during the update process, which requires matrix inversions. This can make the EIF less computationally efficient than the EKF, especially in high-dimensional state spaces.

==== Computational Limitations

A primary disadvantage of the Extended Information Filter is the need to recover a state estimate during the update process.

As explained previously, the EIF must compute:

$
mu_(t-1) = Omega_(t-1)^(-1) xi_(t-1)
$

This operation requires the inversion of the information matrix.

Additional matrix inversions are also required during the prediction step.

In contrast, the EKF generally does not require matrix inversions of comparable size in its prediction and measurement update equations.

Consequently, for high-dimensional state spaces, the EIF is generally considered computationally less efficient than the EKF.

This is one of the main reasons why the EKF has been considerably more popular than the EIF in robotics applications.

==== Sparse Information Matrices

The computational limitations of the EIF do not necessarily apply when the information matrix has a particular structure.

In many robotics problems, interactions between state variables are local. As a consequence, the information matrix may be *sparse*, meaning that most of its elements are zero.

Importantly, this sparsity does not generally translate into sparsity of the covariance matrix.

This property can make the Information Filter particularly advantageous for large-scale estimation problems.

==== Gaussian Markov Random Fields

An Information Filter can be interpreted as a graph in which state variables are represented by nodes.

Two state variables are connected whenever the corresponding off-diagonal element of the information matrix is non-zero.

Therefore:

- Sparse information matrices correspond to sparse graphs.
- Non-zero off-diagonal elements represent dependencies between state variables.
- Zero off-diagonal elements indicate conditional independence between the corresponding variables, given the remaining variables.

These graphs are known as *Gaussian Markov Random Fields (GMRFs)*.

Several algorithms have been developed to efficiently perform estimation and information updates on such structures. One example is *loopy belief propagation*.

In later robotics applications, particularly mapping, the information matrix can be approximately sparse. By exploiting this structure, it is possible to develop Extended Information Filters that are significantly more efficient than both standard Kalman Filters and non-sparse Information Filters.

#note[
The main advantage of the EIF in large-scale robotics problems is not necessarily its basic filtering algorithm, but its ability to exploit the sparsity of the information matrix.

This allows information to be integrated locally without requiring every update to affect the entire state space.
]


=== Comparison Between Gaussian Filters

The following table highlights the main differences between the Kalman Filter family and the Information Filter family:

#block[
  #set text(size: 9pt)
  #table(
  columns: (1.1fr, 1fr, 1fr),
  align: left,
  stroke: none,
  inset: 4pt,
  table.hline(),
  table.header(
    [*Property*],
    [*Kalman Filter family*],
    [*Information Filter family*],
    table.hline(),
  ),
  [Standard algorithm],
  [KF],
  [IF],
  [Nonlinear extension],
  [EKF],
  [EIF],
  [Gaussian representation],
  [Mean and covariance $mu, Sigma$],
  [Information vector and matrix $xi, Omega$],
  [Prediction step],
  [Additive in the moment representation],
  [Requires matrix inversion],
  [Measurement update],
  [Requires matrix inversion],
  [Additive in the information representation],
  [Nonlinear models],
  [Linearized using Jacobians in the EKF],
  [Linearized using Jacobians in the EIF],
  [State estimate recovery],
  [Directly available as $mu$],
  [Requires $mu = Omega^(-1) xi$],
  [Main structural advantage],
  [Efficient moment-based updates],
  [Efficient information integration and sparse representations],
    table.hline()
  )
]


== Nonparametric Filters

Nonparametric filters approximate posterior distributions using a finite number of values, without assuming a fixed functional form such as a Gaussian. Two main approaches are:

- *Histogram filters:* Divide the state space into regions and assign each region a probability, resulting in a piecewise constant approximation of the posterior density.
- *Particle filters:* Represent the posterior using a finite set of random samples (*particles*) drawn from the distribution.

Unlike Gaussian filters, nonparametric techniques can represent complex *multimodal beliefs*, making them particularly suitable for global localization and difficult data association problems. Their main drawback is increased computational complexity.

The approximation accuracy depends on the number of parameters (bins or particles): more parameters generally provide better approximations, while fewer are sufficient for simpler posteriors.

Algorithms that dynamically adjust the number of parameters according to posterior complexity are called *adaptive*. If they also account for available computational resources, they are called *resource-adaptive algorithms*. Particle filters commonly use this approach to balance accuracy and real-time computational constraints.

== Histogram Filter
Histogram filters decompose the state space into finitely many regions and
represent the cumulative posterior for each region by a single probability
value.

When applied to *finite spaces*, such filters are known as *discrete Bayes
filters*; when applied to continuous spaces, they are commonly called *histogram filters*. 

=== Discrete Bayes Filter Algorithm
*Discrete Bayes filters* apply to problems with finite state spaces, where the random variable $X_t$ can take on finitely many values.

We already encountered a discrete Bayes filter when discussing the example of a robot estimating the probability that a door is open. Some of the robotic mapping problems discussed in later chapters also involve discrete random variables.

#example[For example, occupancy grid mapping algorithms assume that each location in the environment is either occupied or free: *the corresponding random variable is binary*. 

It can take on two different values. Thus, finite state spaces
play an important role in robotics.]

The algorithm for a discrete Bayes filter is similar to the general Bayes filter algorithm, but it operates on a finite set of states. The belief is represented as a probability distribution over these states:
#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [The Discrete Bayes Filter],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
    + *Algorithm Discrete_Bayes_filter*({pk,t−1},ut,zt):
    + $quad$ for all k do:
    + $quad quad overline(p)_(k,t) = sum_i p(X_t = x_k | u_t, X_(t-1) = x_i) p_(i,t-1) $
    + $quad quad p_(k,t) = eta p(z_t | X_t = x_k) overline(p)_(k,t)$
    + $quad$ end for
    + $bold("return") {p_(k,t)}$
    ]  
  ]
]

In fact, this algoirthm is derived from the general Bayes filter Algorithm, by replacing the integration with a finite sum. 

The variables $x_i$ and $x_k$ denote individual states, of which
there may only be finitely many. 

The belief at time t is an assignment of a probability to each state $x_k$, denoted $p_(k,t)$. Thus, the input to the algorithm is
a discrete probability distribution $p_(k,t)$, along with the most recent control $u_t$ and measurement $z_t$.

Line 3 calculates the prediction, the belief for the new state based on the control alone. This prediction is then updated in line 4, so as to incorporate the measurement. 

The discrete Bayes filter algorithm is popular in many areas of signal processing, where it is often referred to as the forward pass of a hidden Markov model, or HMM.

===  Continuous State

Of particular interest will be the use of discrete Bayes filters as an approximate inference tool for continuous state spaces. As noted above, such filters are called histogram filters. 

@4.1
#figure(
  image("../images/3/4.1.png", width: 60%),
  caption: [Histogram representation of a continuous random variable.]
) <4.1>
illustrates how a histogram filter represents a random variable and its nonlinear transform. Shown there is the projection of a histogrammed Gaussian through a nonlinear function. The original Gaussian distribution possesses 10 bins. So does the projected probability distribution, but in two of the resulting bins the probability is so close to zero that they cannot be seen in this figure. @4.1 also shows the
correct continuous distributions for comparison.

Histogram filters decompose a continuous state space into finitely many
bins, or regions:
$ "dom"(X_t)= x_(1,t) #sym.union x_(2,t) #sym.union ... x_(K,t) $

Here:
- $X_t$ is the familiar random variable describing the state of the robot at time t. 
- The function dom($X_t$) denotes the state space, which is the universe of possible values that $X_t$ might assume. 
- Each $x_(k,t)$ describes a convex region, these regions together form a partitioning of the state space:
  
$ "For each" i != k: "we have" x_(i,t) #sym.inter x_(k,t) = emptyset " and " x_(i,t) #sym.union.big x_(k,t) = "dom"(X_t) $

A straightforward decomposition of a continuous state space is a multidimensional grid, where each $x_(k,t)$ is a grid cell. 

Through the granularity of the decomposition, we can trade off accuracy and computational efficiency. Fine-grained decompositions infer smaller approximation errors than coarse ones, but at the expense of increased computational complexity.

The discrete Bayes filter assigns to each region $x_(k,t)$ a probability, $p_(k,t)$. Within each region, the discrete Bayes filter carries no further information on the belief distribution. 
Thus, the posterior becomes a piecewise constant PDF, which assigns a uniform probability to each state $x_t$ within each region $x_(k,t)$:
$ p_(x,t) = (p_(k,t))/(|x_(k,t)|) $

Here:
- $|x_k,t|$ is the volume of the region xk,t. 
- If the state space is truly discrete, the conditional probabilities $p(x_(k,t) | u_t, x_(i,t−1))$ and $p(z_t | x_(k,t))$ are well-defined, and the algorithm can be implemented as stated. 
- In continuous state spaces, one is usually given the densities $p(x_t | u_t,x_(t−1))$ and $p(z_t | x_(t))$, which are defined for individual states (and not for regions in state space). - - For cases where each region $x_(k,t)$ is small and of the same size, these densities are usually approximated by substituting $x_(k,t)$ by a representative of this region. 
  #example[For example, we might simply “probe” using the mean state in $x_(k,t):$
  $ hat(x)_(k,t) = |x_(k,t)^(-1)| integral_(x_(k,t)) x_t d x_t $
  
  One then simply replaces:
 $ p(z_t | x_(k,t)) approx p(z_t | hat(x)_(k,t)) $
 $ p(x_(k,t) | u_t, x_(i,t−1)) ≈ η |x_(k,t)| p(hat(x)_(k,t) | u_t, hat(x)_(i,t−1)) $
These approximations are the result of the piecewise uniform interpretation
of the discrete Bayes filter, and a Taylor-approximation analogous to the one used by EKFs
  ]
=== Decomposition Techniques

Continuous state spaces can be decomposed using two approaches:

- *Static decomposition:* Uses a fixed partition chosen in advance, independently of the posterior distribution. It is easier to implement but may waste computational resources.
- *Dynamic decomposition:* Adapts the partition to the shape of the posterior, allocating more resolution to regions with higher probability.

A prominent example of dynamic decomposition is the family of *density trees*, which recursively partition the state space. Regions with high posterior probability receive finer subdivisions, while unlikely regions are represented more coarsely. This provides better approximation quality with fewer bins, potentially reducing computational complexity by orders of magnitude.

An alternative is *selective updating*, which updates only grid cells whose posterior probability exceeds a specified threshold. This can be interpreted as a hybrid decomposition: a fine-grained grid for selected cells and a single coarse region for all remaining cells. By avoiding unnecessary updates, it significantly reduces computational costs and makes grid representations feasible even in higher-dimensional spaces.

In mobile robotics, spatial decompositions are often classified into:

- *Topological representations:* Describe the environment using a graph whose nodes represent significant places, such as intersections, corridors, and dead ends. They provide a coarse representation based on environmental structure.
- *Metric representations:* Typically use regularly spaced grids to represent space independently of environmental features. They provide higher spatial resolution (e.g., grid cells of 10 cm or less), but require greater computational resources.

#note[
  *Key trade-off:* Topological representations prioritize compactness, while metric representations provide greater spatial accuracy at a higher computational cost.
]


=== Binary Bayes Filter in Log-Odds Form

Consider a binary state variable $x$, which does not change over time, and a sequence of observations $z_t$. Instead of directly maintaining the probability of the state, the filter represents the belief using *log-odds*:

#align(center)[
  $ l_t = log(frac(p(x), 1 - p(x))) $
]

where $p(x)$ is the probability that the binary state is true.

The update uses the inverse measurement model $p(x | z_t)$, which estimates the probability of the state given the current observation.

The resulting recursive update is:

#align(center)[
  $ l_t = l_(t-1) +
    log(frac(p(x | z_t), 1 - p(x | z_t))) -
    log(frac(p(x), 1 - p(x))) $
]

The three terms represent:
- $l_(t-1)$: Previous belief in log-odds form.
- The second term: Log-odds of the state estimated from the current observation.
- The third term: Log-odds of the prior probability, which is subtracted to avoid counting the prior twice.

#note[
  *Why use log-odds?* Probability updates involving Bayes' rule require products and divisions. In log-odds form, these operations become additions and subtractions, simplifying recursive belief updates.
]

The algorithm is therefore:
#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Binary Bayes Filter],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
    + *Algorithm binary_Bayes_filter*($l_(t-1),z_t$):
    + $quad l_t & = l_(t-1) +
      log(frac(p(x | z_t), 1-p(x | z_t))) - log(frac(p(x), 1-p(x)))
      $
    + *return* $l_t$
    ]  
  ]
]



==  Binary Bayes Filters with Static State

Certain problems in robotics are best formulated as estimation problems with
binary state that does not change over time. 

Those problems are addressed by the binary Bayes filter. 

Problems of this type arise if a robot estimates a fixed binary quantity in the environment from a sequence of sensor measurements. 

#example[For example, a robot might want to know if a door is open or closed, in a context where the door state does not change during sensing.]

#definition[Occupancy grid maps][A type of map that represents the probability of occupancy in each cell of a grid.]

#example[Another example of binary Bayes filters with static state are *occupancy grid
maps*]

When the state is static, the belief is a function only of the measurements:
$ "belt"(x)= p(x | z_(1:t),u_(1:t)) = p(x | z_(1:t)) $

where the state is chosen from two possible values, denoted by x and $not$x. 

In particular, we have: $"belt"(not x)=1 − "belt"(x)$

The lack of a time index for the state x reflects the fact that the state does not change.

Naturally, binary estimation problems of this type can be tackled using
the discrete Bayes filter. However, the belief is commonly implemented as a log odds ratio. 

The odds of a state x is defined as the ratio of the probability of this event divided by the probability of its negate:
$ P(x) / P(not x) = p(x) / (1 - p(x)) $

The log odds is the logarithm of this expression: 
$ l(x) colon.eq log p(x) / (1 - p(x)) $

The log-odds representation has an important computational advantage: $l_t$ ranges from $-infinity$ to $+infinity$, avoiding numerical truncation problems associated with probabilities close to 0 or 1. Moreover, the update is *additive*, making belief updates computationally simple.

Unlike conventional Bayes filters, the binary Bayes filter uses an *inverse measurement model* $p(x | z_t)$, rather than the forward model $p(z_t | x)$. It directly estimates the probability of the binary state given an observation.

Inverse models are particularly useful when the measurement space is much more complex than the state space. 

#example[For example, estimating whether a door is closed from camera images is easier by directly predicting $p(x | z_t)$ than by modelling the distribution of all possible images of a closed door.]

The original posterior probability can be recovered from the log-odds representation using the inverse transformation:

#align(center)[
  $ 
    "bel"_t(x) = p(x) = frac(1, 1 + e^(-l_t))
  $
]

#note[
  The log-odds to probability transformation is the *sigmoid function*, mapping values from $(- infinity,+ infinity)$ to $(0,1)$ In particular, $l_t = 0$ corresponds to a probability of $0.5$.
]

#note[
  *Key idea:* Log-odds transform probabilities from the interval [0,1] into $( -infinity, +infinity )$, allowing Bayesian updates to be performed through simple additions and subtractions.
]

==  The Particle Filter
The particle filter is an alternative nonparametric implementation of the Bayes filter. 

Just like histogram filters, particle filters approximate the posterior by a finite number of parameters. However, they differ in the way these parameters are generated, and in which they populate the state space. 

The key idea of the particle filter is to represent the posterior bel($x_t$) by a set of random state samples drawn from this posterior.

@4.3

#figure(
  image("../images/3/4.3.png", width: 60%),
  caption: [The “particle” representation used by particle filters.]
)<4.3>

illustrates this idea for a Gaussian. Instead of representing the distribution by a parametric form — _ 
which would have been the exponential function that defines the density of a normal distribution_— particle filters represent a distribution by a set of
samples drawn from this distribution. 

Such a representation:
- Is approximate but it is nonparametric, and therefore can represent a much wider space of distributions than, for example, Gaussians. 
- Is able to model nonlinear transformations of
random variables, as shown in @4.3.

In particle filters, the samples of a posterior distribution are called particles and are denoted as:
$ chi_t colon.eq x_t^([1]), x_t^([2]), dots, x_t^([M]) $

Here:
- M denotes the number of particles in the particle
set $X_t$. 
- In practice, the number of particles M is often a large number, e.g.,
M =1000. 
- In some implementations M is a function of t or other quantities related to the belief bel($x_t$).
- Each particle $x_T^([m])$ $("with" 1 <= m <= M)$ is a concrete instantiation of the state at time t. 

#note[Put differently, a particle is a hypothesis as to what the true world state may be at time t.]

=== Particle Filter Algorithm

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  caption: [Particle filter],
)[
  #set text(size: 9pt)
  #block(
    inset: 10pt,
    stroke: 0.5pt,
    radius: 4pt,
  )[
    #align(left)[
      + *Algorithm particle_filter*($X_(t-1), u_t, z_t$):
      + $ quad overline(X)_t = X_t = emptyset$
      + $quad$*for* $m = 1$ *to* $M$ *do*
      + $quad quad$ *sample* $x_t^([m]) tilde p(x_t | u_t, x_(t-1)^([m]))$
      + $quad quad$ $w_t^([m]) = p(z_t | x_t^([m]))$
      + $quad quad $$bar(X)_t = bar(X)_t + chevron.l x_t^([m]), w_t^([m]) chevron.r $
      + $quad$ *endfor*
      + $quad$ *for* $m = 1$ *to* $M$ *do*
      + $quad quad$ *draw* $i$ *with probability* $ prop w_t^([i])$
      + $quad quad$ *add* $x_t^([i])$ *to* $X_t$
      + $quad$ *endfor*
      + *return* $X_t$
    ]
  ]
]

The intuition behind particle filters is to approximate the belief $"bel"(x_t)$ using a finite set of particles $X_t$. Ideally, the likelihood of a state hypothesis being included in the particle set should be proportional to its Bayes filter posterior:

#align(center)[
  $x_t^((m)) tilde p(x_t | z_(1:t), u_(1:t))$
]

Consequently, regions with a higher concentration of particles have a higher probability of containing the true state. This property holds asymptotically as $M -> infinity$. For finite $M$, the approximation is slightly different, although the difference is usually negligible when the number of particles is sufficiently large (e.g., $M >= 100$).

Like other Bayes filters, particle filters construct the belief recursively, using the previous particle set $X_(t-1)$ to generate the new set $X_t$.

Given the previous particles, the control $u_t$, and the measurement $z_t$, the algorithm first generates a temporary particle set $bar(X)_t$, representing the predicted belief, and then transforms it into $X_t$, which approximates the posterior.

The algorithm consists of three main steps:

+ *Sampling:* For each particle $x_(t-1)^((m))$, generate a hypothetical state at time $t$ by sampling from the state transition distribution:

  #align(center)[
    $x_t^((m)) tilde p(x_t | u_t, x_(t-1)^((m)))$
  ]

  This requires the ability to sample from the transition model. After processing all $M$ particles, the resulting set represents the predicted belief before incorporating the measurement.

+ *Importance weighting:* Assign each particle an *importance factor* based on the likelihood of the current measurement:

  #align(center)[
    $w_t^((m)) = p(z_t | x_t^((m)))$
  ]

  The importance factor measures how likely the observation is under the corresponding particle. The resulting weighted particle set approximates the Bayes filter posterior.

+ *Resampling:* Draw $M$ particles with replacement from the temporary set, with selection probabilities proportional to their importance weights.

  This transforms the particle distribution from the predicted belief into an approximation of the posterior:

  #align(center)[
    $"bel"(x_t) = eta p(z_t | x_t) overline("bel")(x_t)$
  ]

  where $eta$ is a normalization constant and $overline("bel")(x_t)$ is the predicted belief.

  Since sampling occurs with replacement, the resulting set may contain duplicate particles. Particles with low importance weights are less likely to survive.

=== Importance of Resampling

An alternative particle filter can avoid resampling and instead maintain an importance weight for each particle, initialized to $1$ and updated multiplicatively:

#align(center)[
  $w_t^((m)) = p(z_t | x_t^((m))) w_(t-1)^((m))$
]

Although this approach still approximates the posterior, many particles may remain in regions of low posterior probability, requiring a much larger particle set.

Resampling implements the Darwinian principle of *survival of the fittest*: particles with higher importance weights are more likely to survive, concentrating the particle set in regions of high posterior probability. This allows the filter to allocate computational resources where they are most useful.


=== Importance Sampling

The derivation of the particle filter relies on the idea of *importance sampling*. Consider the problem of computing an expectation with respect to a target probability density function $f$, when samples are only available from a different density $g$, as shown in @4.4

#figure(
  image("../images/3/4.4.png", width: 60%),
  caption: [Illustration of importance factors in particle filters.]
)<4.4>
#set enum(numbering: "a)")
in which:
+ We seek to approximate the target density f. 
+ Instead of sampling from f directly, we can only generate samples from a different density, g. Samples drawn from g are shown at the bottom of this diagram. 
+ A sample of f is obtained by attaching the weight
$ f(x)/g(x) $ to each sample x. 

In particle filters, f corresponds to the belief bel($x_t$) and g to the belief bel($x_{t-1}$).

#set enum(numbering: "1)")

#example[For example, we may want to compute the probability that a random variable $x$ belongs to a set $A$. Using the indicator function $I(x in A)$, which is equal to 1 if $x in A$ and 0 otherwise, this probability can be expressed as:

#align(center)[
  $
    E_f [I(x in A)]
    &= integral f(x) I(x in A) dif x \
    &= integral frac(f(x), g(x)) g(x) I(x in A) dif x \
    &= E_g [w(x) I(x in A)]
  $
]

where

#align(center)[
  $w(x) = frac(f(x), g(x))$
]

is the *importance weight*, which compensates for the mismatch between the target distribution $f$ and the proposal distribution $g$.

For this transformation to be valid, the proposal density must satisfy the support condition:

#align(center)[
  $f(x) > 0 => g(x) > 0$
]
]

In other words, every state that can be generated from the target distribution must also have a non-zero probability of being generated from the proposal distribution.

=== Importance Sampling Algorithm

The density $f$ is called the *target distribution*: it is the distribution from which we would like to obtain samples, even though direct sampling may be impossible.

Instead, we generate $M$ particles from a *proposal distribution* $g$. These particles are distributed according to $g$, rather than $f$.

For any set $A$, the fraction of generated particles belonging to $A$ converges to the probability assigned to $A$ by $g$:

#align(center)[
  $
    frac(1, M) sum_(m=1)^M I(x^((m)) in A)
    -> integral_A g(x) dif x
  $
]

To compensate for the difference between the two distributions, each particle is assigned an importance weight:

#align(center)[
  $w^((m)) = frac(f(x^((m))), g(x^((m))))$
]

These weights represent the *unnormalized probability mass* associated with each particle. Consequently, the weighted particle set converges to the target distribution:

#align(center)[
  $
    (sum_(m=1)^M w^((m)))^(-1)
    sum_(m=1)^M I(x^((m)) in A) w^((m))
    -> integral_A f(x) dif x
  $
]

The sum of the importance weights acts as a normalizing factor. Thus, although particles are generated according to $g$, their weighted contributions approximate the desired distribution $f$.

Under mild conditions, this approximation converges to the desired expectation for arbitrary sets $A$. In most cases, the convergence rate is $O(1/sqrt(M))$, where $M$ is the number of samples. The constant factor depends on the similarity between $f$ and $g$: the closer the two distributions are, the more effective importance sampling becomes.

=== Importance Sampling in Particle Filters

In particle filters, the target distribution $f$ corresponds to the target belief $"bel"(x_t)$.

Assuming that the particles in $X_(t-1)$ are asymptotically distributed according to $"bel"(x_(t-1))$, the proposal distribution $g$ corresponds to the product:

#align(center)[
  $
    g(x_t) = p(x_t | u_t, x_(t-1)) "bel"(x_(t-1))
  $
]

This is the proposal distribution used to generate the particles. It combines the previous belief with the state transition model, producing samples that represent the predicted state distribution.

=== Practical Considerations and Properties of Particle Filters

Particle filters represent continuous beliefs through discrete samples. 

==== Density Extraction

Particle filters represent continuous beliefs through discrete weighted samples. *Density estimation* reconstructs a continuous probability density from these particles, allowing estimates at any point in the state space.

@4.5 illustrates four approaches:

- *Gaussian approximation:* estimates the mean and covariance of the particles. It is computationally efficient but suitable only for unimodal distributions, as it cannot capture multiple modes.
- *K-means clustering:* approximates complex or multimodal distributions using mixtures of Gaussians.
- *Histogram:* divides the state space into bins and sums the weights of particles within each bin. It supports multimodal distributions and efficient lookups, but has exponential space complexity with the number of dimensions.
- *Density tree:* reduces the memory requirements of histograms through a hierarchical representation, at the cost of logarithmic lookup complexity in the tree depth.
- *Kernel density estimation (KDE):* places a kernel (e.g. a Gaussian) at each particle and combines them into a smooth continuous density. It is simple and supports multimodal distributions, but evaluating the density requires time linear in the number of particles.

The choice depends on the application:
- *Gaussian approximation:* sufficient when only the mean is needed for robot control.
- *Histograms and Gaussian mixtures:* suitable when detailed uncertainty and multimodal distributions must be represented.
- *Density trees and KDE:* useful when combining densities from multiple robots, particularly through density multiplication.

#set enum(numbering: "a)")
#figure(
  image("../images/3/4.5.png", width: 59%),
  caption: [Different ways of extracting densities from particles:
  + Density and sample set approximation
  + Gaussian approximation (mean and variance)
  + histogram approximation
  + Kernel density estimate. 
  
  The choice of approximation strongly depends on the specific application and the computational resources]
)<4.5>
#set enum(numbering: "1)")

==== Sampling Variance

*Sampling variance* is the variability introduced by drawing a finite number of random samples from a probability distribution. Sample statistics, such as the mean and variance, may differ from those of the original distribution.

In particle filters, this causes different particle sets representing the same belief to produce slightly different approximations.

@4.6 illustrates this effect by repeatedly sampling from a Gaussian and applying the same nonlinear transformation:

- *25 particles (upper row):* kernel density estimates can differ significantly from the true belief, exhibiting high variability.
- *250 particles (lower row):* estimates become more accurate and consistent, reducing sampling variance.

*Increasing the number of particles reduces sampling variance*, providing a more reliable approximation of the true belief. In practice, a sufficiently large particle set keeps the estimated belief close enough to the true distribution for robot localization and control.

#figure(
  image("../images/3/4.6.png", width: 70%),
  caption: [ Variance due to random sampling. Samples are drawn from a Gaussian and passed through a nonlinear function. Samples and kernel estimates resulting from repeated sampling of 25 (left column) and 250 (right column) samples are
shown. Each row shows one random experiment.]
)<4.6>

==== Resampling

Repeated resampling amplifies *sampling variance*, progressively reducing particle diversity.

#example[Consider a robot that remains stationary, has no sensors, and does not know its location. Since its state never changes, its belief should remain identical to the initial one.]

However, repeated resampling randomly eliminates particles. Since the motion model is deterministic, no new states are introduced. Eventually, all particles become identical copies of a single sample, creating a false impression of certainty.

Thus, even though the variance of the particle set decreases, its accuracy as an approximation of the true belief decreases.

Two main strategies reduce sampling error:

- *Reducing resampling frequency:* resampling should occur only when necessary. If the state is static, it should be suspended. Multiple measurements can still be integrated by updating the importance weights:

  #align(center)[
    $
    w_t^m = cases(
      1 & quad quad "if resampling took place",
      p(z_t | x_t^m) w_(t-1)^m & quad quad "otherwise"
    )
    $
  ]

  A common criterion for deciding when to resample is the variance of importance weights:
  - Low variance: weights are similar, so resampling is unnecessary.
  - High variance: weights are concentrated on a few particles, so resampling is beneficial.

- *Low-variance sampling:* instead of independently drawing a random number for each particle, a single random number is used to generate a sequence of equally spaced samples. Each particle is still selected with probability proportional to its weight.

  The procedure is illustrated in Figure @4.7 
  #figure(
    image("../images/3/4.7.png", width: 100%),
    caption: [ Principle of the low variance resampling procedure. We choose a random number r and then select those particles that correspond to $u = r +(m - 1) · M^(−1)$ where $m =1,dots,M$.]
  )<4.7>

  and the algorithm is:

  #figure(
    kind: "algorithm",
    supplement: [Algorithm],
    caption: [Particle filter],
  )[
    #set text(size: 9pt)
    #block(
      inset: 10pt,
      stroke: 0.5pt,
      radius: 4pt,
    )[
      #align(left)[
        + *Algorithm Low_variance_sampler*($chi_t, W_t$):
        + $ quad overline(chi)_t  = emptyset$
        + $quad r = "rand"(0, M^(−1))$
        + $quad c = w_t^([1])$
        + $quad i = 1$
        + $quad$ *for* $m = 1$ *to* $M$ *do*
        + $quad quad$ $U = r + (m - 1) M^(−1)$
        + $quad quad$ *while* $U > c$ *do*
        + $quad quad quad$ $i = i + 1$
        + $quad quad quad$ $c = c + w_t^([i])$
        + $quad quad$ *endwhile*
        + $quad quad$ *add* $x_t^([i])$ *to* $overline(chi)_t$
        + $quad$ *endfor*
        + *return* $overline(chi)_t$
      ]
    ]
  ]

  Its main advantages are:
  - More systematic coverage of the particle distribution.
  - No particle loss when all importance weights are equal.
  - Linear computational complexity, $O(M)$, compared with $O(M log M)$ for typical independent sampling implementations.

- *Stratified sampling* divides particles into subsets and performs resampling in two stages:

  1. Determine how many particles to draw from each subset according to its total weight.
  2. Randomly select individual particles within each subset, possibly using low-variance sampling.

  It reduces sampling variance and is particularly effective when tracking multiple distinct hypotheses.

==== Sampling Bias

Using a finite number of particles also introduces *sampling bias* in the posterior estimate.

Consider the extreme case of only one particle ($M=1$). Resampling must always select that particle, regardless of its importance weight. Consequently, the measurement probability has no influence on the result, and the filter ignores all observations.

The reason is the normalization of importance weights: with only one particle, its normalized weight is always one:

$
P("draw " x_t^m) = w_t^m / w_t^m = 1
$

More generally, normalization reduces the dimensionality of the weight space from $M$ to $M-1$, reducing the available degrees of freedom. This effect becomes less significant as the number of particles increases.

==== Particle Deprivation

*Particle deprivation* occurs when no particles remain near the true state, even though that region has high likelihood.

It results from random sampling: an unlucky sequence of resampling operations can eliminate all particles near the correct state. Although the probability is usually exponentially small in $M$, it remains greater than zero.

A simple mitigation is to introduce a small number of randomly generated particles after each resampling step. This can restore diversity, but it also introduces an error in the posterior estimate. Therefore, it should be considered a last resort.

==== Choosing the Number of Particles

The quality of particle-based representations generally improves with the number of samples. However, there is no universal optimal number.

The required number depends mainly on:
- *State-space dimensionality:* higher-dimensional spaces require more particles.
- *Distribution uncertainty:* broad distributions require more samples than distributions concentrated in a small region.

For example, uniform distributions generally require significantly more particles to achieve an accurate representation.