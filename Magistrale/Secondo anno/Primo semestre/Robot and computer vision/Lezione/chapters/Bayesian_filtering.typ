#import "@preview/scholia:0.1.0": *
= Bayesian Filtering
Robotics is the science of perceiving and manipulating the physical world through computer-controlled devices. Robots interact with their environment using sensors and actuators, but their operation is affected by several sources of uncertainty. These include unpredictable environments, sensor limitations and noise, inaccurate actuation, approximations in internal models, and computational constraints that require the use of approximate algorithms. While uncertainty can be minimized in structured environments, it becomes a major challenge in dynamic and unpredictable scenarios, such as autonomous driving or domestic robotics. Therefore, managing uncertainty is essential for developing robust and reliable robotic systems capable of operating in the real world.

== Probabilistics Robotics 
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