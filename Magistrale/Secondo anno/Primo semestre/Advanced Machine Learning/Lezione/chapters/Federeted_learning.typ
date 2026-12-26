#import "@preview/scholia:0.1.0": *
= Federeted Learning
The standard setting in Machine Learning (ML) considers a centralized dataset processed in a
tightly integrated system.

But in the real world data is often decentralized across many parties

#figure(
  image("../images/7/1.png", width: 80%)
)

== Decentralized Data
We need to consider a decentralized setting where data is distributed across multiple devices or nodes, each with its own local dataset. This is particularly relevant in scenarios where data privacy and security are paramount, such as in healthcare or finance.

But we need to care about the following issues:
+ Sending the data may be too costly: 
  - Self-driving cars are expected to generate several TBs of data a day
  - Some wireless devices have limited bandwidth/power 
+ Data may be considered too sensitive
  - We see a growing public awareness and regulations on data privacy
  - Keeping control of data can give a competitive advantage in business and research

  == Limitations of Local Learning
If each party trains a model independently without collaboration, they face two main issues:
+ The local dataset may be *too small*:
  - Sub-par predictive performance (e.g., due to overfitting)
  - Non-statistically significant results (e.g., medical studies)
+ The local dataset may be *biased*: not representative of the target distribution

== A Broad Definition of Federated Learning
Federated Learning (FL) aims to *collaboratively train a ML model* while *keeping the data decentralized*.

The general iterative workflow proceeds as follows:

#block(
  width: 100%,
  stroke: 0.6pt + palettes.light.def,
  inset: 10pt,
  radius: 6pt,
)[
  *Algorithm:* Federated Learning workflow:

  + $quad$ *Initialize model* on the central server and distribute it to the parties.
  + $quad$ Each party makes an *update* using its local dataset.
  + $quad$ Parties share their *local updates* with the server for aggregation.
  + $quad$ The server *aggregates updates* and sends the updated model back to the parties.
  + $quad$ Parties update their copy of the model and *iterate*.
]

The goal is for the final model to be *as good as the centralized solution* (ideally), or at least *better than what each party can learn on its own*.

== Key Differences with Distributed Learning
- *Data distribution:*
  - In *distributed learning*, data is centrally stored (e.g., in a data center). The main goal is to train faster, and we control how data is distributed across workers (usually uniformly at random).
  - In *FL*, data is naturally distributed and generated locally. Data is *non-i.i.d.* (not independent and identically distributed) and generally imbalanced.
- *Additional challenges in FL:*
  - Enforcing privacy constraints
  - Dealing with possibly limited reliability/availability of participants
  - Achieving robustness against malicious parties

== Types of Federated Learning

Federated Learning systems can be categorized along two main dimensions: the *scale and nature of the participating parties* (cross-device vs. cross-silo) and the *communication topology* used to coordinate training (server orchestrated vs. fully decentralized).

=== Cross-device vs. Cross-silo FL
This distinction depends on who is participating in the federation. *Cross-device FL* typically involves edge devices such as smartphones or IoT sensors, whereas *cross-silo FL* involves a smaller number of organizations (e.g., hospitals, banks, or companies) collaborating on a shared task.

#align(center,
  table(
    columns: 2,
    stroke: none,
    table.hline(stroke: 1pt + palettes.light.def),
    [*Cross-device FL*], [*Cross-silo FL*],
    table.hline(stroke: 1pt + palettes.light.def),
    [Massive number of parties (up to $10^10$)], [2–100 parties],
    [Small dataset per party (could be size 1)], [Medium to large dataset per party],
    [Limited availability and reliability], [Reliable parties, almost always available],
    [Some parties may be malicious], [Parties are typically honest],
    table.hline(stroke: 1pt + palettes.light.def)
  )
)

=== Server Orchestrated vs. Fully Decentralized FL
This distinction refers to how model updates are exchanged and aggregated. In *server orchestrated FL*, a central server coordinates the process and aggregates updates from all clients. In *fully decentralized FL* (also known as peer-to-peer FL), there is no central authority: parties communicate directly with their neighbors to perform local aggregations.

#align(center,
  table(
    columns: 2,
    stroke: none,
    table.hline(stroke: 1pt + palettes.light.def),
    [*Server orchestrated FL*], [*Fully decentralized FL*],
    table.hline(stroke: 1pt + palettes.light.def),
    [Server-client communication], [Device-to-device communication],
    [Global coordination, global aggregation], [No global coordination, local aggregation],
    [Server is a single point of failure and may become a bottleneck], [Naturally scales to a large number of devices],
    table.hline(stroke: 1pt + palettes.light.def)
  )
)

== A Booming Topic
In *2016:* The term FL is first coined by Google researchers.

In *2020:* more than 1,000 papers on FL in the first half of the year (compared to just 180 in 2018).
- Real-world deployments by companies and researchers.
- Open-source libraries: PySyft, TensorFlow Federated, FATE, Flower, Substra, etc.
- Highly multidisciplinary: involves machine learning, numerical optimization, privacy & security, networks, systems, and hardware.

== A Baseline Algorithm: FedAvg
FedAvg (Federated Averaging) is a simple and widely used algorithm for FL. It extends the classic Stochastic Gradient Descent (SGD) algorithm to the federated setting by allowing each party to perform multiple local updates before averaging the model parameters across parties.
=== Basic Notations
- We consider a set of $K$ parties (clients).
- Each party $k$ holds a dataset $cal(D)_k$ of $n_k$ points.
- Let $cal(D) = cal(D)_1 union dots.c union cal(D)_K$ be the joint dataset and $n = sum_k n_k$ the total number of points.
- We want to solve problems of the form $ min_(theta in RR^p) F(theta; cal(D)) $ where:
  $ F(theta; cal(D)) = sum_(k=1)^K n_k / n F_k (theta; cal(D)_k) $
  and
  $ F_k (theta; cal(D)_k) = sum_(d in cal(D)_k) f(theta; d) $
- $theta in RR^p$ are model parameters (e.g., weights of a logistic regression or neural network).
- This covers a broad class of ML problems formulated as empirical risk minimization.

=== FedAvg (aka Local SGD)

#block(
  width: 100%,
  stroke: 0.6pt + palettes.light.def,
  inset: 10pt,
  radius: 6pt,
)[
  *Algorithm:* `FedAvg` (server-side)

  *Parameters:* client sampling rate $rho$
  + $quad$ Initialize $theta$
  + $quad$ *for* each round $t = 0, 1, dots$ *do*
  + $quad quad$ $cal(S)_t <-$ random set of $m = ceil(rho K)$ clients
  + $quad quad$ *for* each client $k in cal(S)_t$ in parallel *do*
  + $quad quad quad$ $theta_k <- "ClientUpdate"(k, theta)$
  + $quad quad$ $theta <- sum_(k in cal(S)_t) n_k / n theta_k$
]

*Explanation (Server-side):*
- *Initialization:* The server creates the initial global model parameters $theta$.
- *Client sampling:* At each communication round $t$, rather than waiting for all $K$ clients (which can be huge or unreliable in cross-device FL), the server randomly selects a fraction $rho$ of them, forming the subset $cal(S)_t$ of size $m = ceil(rho K)$.
- *Parallel local training:* Each selected client $k$ receives the current global model $theta$ and runs `"ClientUpdate"` locally on its own dataset $cal(D)_k$ in parallel.
- *Weighted aggregation:* Once the clients return their updated parameters $theta_k$, the server computes the new global model as a weighted average based on the size $n_k$ of each client's dataset relative to the total number of samples $n$.

#block(
  width: 100%,
  stroke: 0.6pt + palettes.light.def,
  inset: 10pt,
  radius: 6pt,
)[
  *Algorithm:* `ClientUpdate(k, θ)` (client-side)

  *Parameters:* batch size $B$, number of local steps $L$, learning rate $eta$
  + $quad$ *for* each local step $1, dots, L$ *do*
  + $quad quad$ $cal(B) <-$ mini-batch of $B$ examples from $cal(D)_k$
  + $quad quad$ $theta <- theta - n_k / B eta sum_(d in cal(B)) nabla f(theta; d)$
  + $quad$ Send $theta$ to server
]

*Explanation (Client-side):*
- *Local loop:* Starting from the global model $theta$ received from the server, client $k$ executes $L$ consecutive steps of mini-batch Stochastic Gradient Descent (SGD).
- *Mini-batch sampling:* At each step, it draws a mini-batch $cal(B)$ of $B$ local examples from $cal(D)_k$ without exposing the raw data.
- *Gradient update:* It updates its local copy of $theta$ using learning rate $eta$. The factor $n_k / B$ rescales the sum of gradients over the mini-batch so that it is an unbiased estimator of the full local objective gradient $nabla F_k(theta; cal(D)_k)$.
- *Communication:* After completing all $L$ local steps, the client sends only the updated model parameters $theta$ back to the server.

*Key properties:*
- For $L = 1$ and $rho = 1$, it is equivalent to classic parallel SGD: updates are aggregated and the model synchronized at each step.
- For $L > 1$, each client performs multiple local SGD steps before communicating, which reduces the number of communication rounds (often the bottleneck in FL, especially in the cross-device setting).
- Empirically achieves better generalization than parallel SGD with a large mini-batch.
- Convergence to the optimal model can be guaranteed for i.i.d. data [Stich, 2019; Woodworth et al., 2020], but issues arise in strongly non-i.i.d. cases.