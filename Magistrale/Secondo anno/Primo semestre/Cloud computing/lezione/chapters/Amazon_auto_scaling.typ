#import "@preview/scholia:0.1.0": *
= Amazon auto scaling
Amazon EC2 Auto Scaling is a service that automatically adjusts the number of Amazon EC2 instances in a fleet based on demand.

== Traditional Deployment

In traditional monolithic deployments, the application's database, API, and business logic coexist on a single physical or virtual server.

As the user base grows, the system's ability to maintain a consistent *Quality of Service (QoS)* deteriorates because the available resources become insufficient to handle the increasing workload.

The only available scaling strategy in this setup is *vertical scaling*, which consists of increasing the resources of a single machine, such as:
- CPU processing power.
- RAM capacity.
- Storage capacity.

=== Vertical Scaling

#definition[Vertical scaling][(scale up / scale down) consists of increasing or decreasing the resources assigned to a single machine.]

For example, upgrading a server from 4 to 8 CPUs or increasing its RAM from 16 GB to 32 GB.

=== Limitations of Vertical Scaling

Its main limitation is that it remains constrained by the maximum capacity of a single machine and does not eliminate the single point of failure.


However, this approach introduces two major limitations:

- *Single Point of Failure (SPOF):* since all application components run on the same machine, its failure brings down the entire application.
- *Increasing hardware costs:* upgrading a machine becomes progressively more expensive due to the nonlinear growth of hardware prices. For example, a 16 TB SSD can cost more than twice as much as an 8 TB SSD.

These limitations paved the way for cloud-based architectures, where scalability and resilience can be achieved through distributed resources rather than continuous hardware upgrades.

== Layered Architecture

In modern architectures, applications are organized into separate layers to distinguish between:

- *Stateless components:* such as web servers and APIs, which do not maintain client-specific persistent state between requests.
- *Stateful components:* such as databases and persistent storage, which maintain application data across requests and failures.

This separation allows the two types of workloads to be designed, deployed, and scaled independently.

In particular:

- *Stateless layers* can scale horizontally by replicating application instances across multiple machines. Incoming requests can be distributed among these instances without requiring them to share local application state.
- *Stateful layers* require specialized handling to preserve data consistency, durability, and availability. Their scaling strategies must account for storage capacity and I/O performance.

As user demand grows, the stateless layer typically requires additional CPU and processing capacity, whereas the persistence layer depends more heavily on I/O performance and storage optimization.

*Key takeaway:* Stateless and stateful workloads should be designed, deployed, and scaled independently.

== Horizontal Scaling

#definition[Horizontal scaling][(scale out / scale in) consists of adding or removing machines instead of upgrading the resources of a single machine.]

For example, rather than upgrading one server from 4 to 8 CPUs, we can deploy two servers with 4 CPUs each and distribute the workload between them.

This approach provides:
- Greater scalability, since additional machines can be introduced as demand increases.
- Improved resilience, since the failure of one instance does not necessarily bring down the entire application.
- Better resource utilization, since capacity can be adjusted according to workload requirements.

=== Load Balancer
#definition[Load Balancer][In horizontally scaled systems, a *load balancer* acts as the single entry point for client requests, distributing incoming traffic among multiple application instances.]

Its main objectives are:
- Optimize resource utilization.
- Minimize response time.
- Ensure high availability.
- Prevent individual instances from becoming overloaded.

Modern cloud load balancers continuously perform *health checks* to verify that application instances are functioning correctly. They can also cooperate with other cloud services to dynamically adjust the number of active instances according to workload changes.

Common scheduling algorithms include:

- *Round Robin (RR):* sequentially forwards each request to the next available node, distributing requests in a circular order.
- *Least Used (LU):* selects the node with the lowest current load, directing traffic towards the least busy instance.

*Key takeaway:* Load balancing enables elasticity and resilience by distributing incoming traffic across multiple application instances.
=== Load-balanced Application

In a typical horizontally scaled application, multiple copies of the same service run simultaneously to handle customer traffic.

From the end user's perspective, the application exposes a single interface. Behind this interface, however, multiple identical virtual machines (EC2 instances) are running, each handling a portion of the incoming requests.

Managing such a fleet of instances manually can become cumbersome, especially when the workload changes over time.

Amazon EC2 provides *Auto Scaling groups* to simplify this management.

An Auto Scaling group allows us to define a minimum and maximum number of identical EC2 instances, automatically adjusting the size of the group according to demand.

This is particularly useful when managing a fleet of EC2 instances that must handle a variable workload.

=== Auto Scaling Groups

An *Auto Scaling group (ASG)* is a collection of multiple Amazon EC2 instances that:

- Share the same characteristics, forming a fleet of homogeneous virtual machines.
- Are treated as a single logical group for scaling and management purposes.

Auto Scaling groups can automatically:

- *Scale the number of instances:* perform horizontal scaling by launching additional instances (scale out) or terminating existing ones (scale in).
- *Maintain a fixed number of instances:* automatically replace failed instances to preserve the desired fleet size. This is also known as failure recovery or fleet management.

An Auto Scaling group can contain EC2 instances belonging to the same AWS Region, distributed across one or more *Availability Zones (AZs)* within that Region.

Distributing instances across multiple Availability Zones improves availability because the application does not depend on a single physical data center.

=== Launch Configuration

Every Auto Scaling group is associated with a configuration that describes how new EC2 instances must be created.

A *Launch Configuration* specifies the parameters required to launch new instances belonging to the group, including the characteristics of the virtual machines.

Important properties:

- Only one launch configuration can be attached to an Auto Scaling group at a time.
- A new or updated launch configuration can be introduced to change the parameters used for future instances.
- Existing instances are not automatically modified when the configuration changes.
- When Auto Scaling needs to scale out, newly launched instances use the currently associated configuration.
- During scale-in operations, AWS may prioritize terminating instances launched using an older configuration, depending on the termination policy.

*Note:* Launch Configurations are a legacy AWS mechanism. For modern deployments, AWS recommends using *Launch Templates*, which provide additional features and are required for several newer EC2 capabilities.

== Auto Scaling (AWS Service)

*Amazon EC2 Auto Scaling* is an AWS web service designed to automatically launch or terminate EC2 instances according to predefined conditions.

It determines how the number of instances in an Auto Scaling group should change based on three main mechanisms:

1. *User-defined policies:* specify how the system should react to monitored conditions.
2. *Schedules:* define scaling actions that must occur at specific times.
3. *Health checks:* detect unhealthy instances and replace them to maintain the desired capacity.

Examples of scaling actions:

- *Policy-based scaling:* launch an additional instance whenever the average CPU utilization exceeds 80% for ten minutes.
- *Scheduled scaling:* reduce the number of application instances over the weekend when demand is expected to decrease.
- *Failure recovery:* automatically replace an instance when it becomes unhealthy.

The service aims to ensure that the number of running EC2 instances:

- Increases automatically during demand spikes (*scale out*).
- Decreases automatically during periods of low demand (*scale in*).
- Remains at the desired capacity when instances fail, by replacing unhealthy instances.

=== Auto Scaling Ecosystem

Amazon Auto Scaling works together with other AWS services to monitor application performance, distribute traffic, and dynamically adjust the number of EC2 instances.

The three main components involved:
- Amazon CloudWatch (CW).
- Elastic Load Balancer (ELB).
- Amazon EC2 Auto Scaling.

==== Amazon CloudWatch (CW)

CloudWatch provides monitoring and collects metrics about EC2 instances and the application workload.

Examples of monitored metrics include:
- CPU utilization.
- Disk I/O operations and throughput.
- Network I/O traffic.

These metrics provide information about the current workload and can be used as triggers for scaling policies.

==== 2. Elastic Load Balancer (ELB)

The Elastic Load Balancer distributes incoming traffic across multiple EC2 instances, potentially located in different Availability Zones within the same Region.

It also performs periodic health checks on registered instances:
- Healthy instances continue receiving traffic.
- Unhealthy instances stop receiving traffic until they become healthy again or are replaced.

Health information and load balancer metrics can be used by CloudWatch and Auto Scaling to coordinate scaling and recovery operations.

==== Amazon EC2 Auto Scaling

Auto Scaling uses monitoring data and configured policies to determine when the number of EC2 instances must change.

It supports two fundamental operations:

- *Scale out:* launch additional EC2 instances when demand increases.
- *Scale in:* terminate EC2 instances when demand decreases.

Scaling policies can respond to different metrics, such as CPU utilization, network traffic, and application latency.

==== Overall workflow

1. CloudWatch monitors the workload and collects performance metrics.
2. Scaling policies evaluate these metrics against predefined thresholds.
3. Auto Scaling launches or terminates instances according to the policies.
4. The Elastic Load Balancer distributes incoming traffic across the available healthy instances.
5. Health checks help identify failed instances so that Auto Scaling can replace them and maintain the desired capacity.

*Key takeaway:* CloudWatch monitors the system, Elastic Load Balancing distributes traffic, and EC2 Auto Scaling dynamically adjusts the number of instances to provide elasticity, availability, and resilience.

=== Auto scaling loop
#figure(
    image("../images/5/auto_scaling.png", width: 60%),
    caption: "Auto scaling loop",
)

=== Health Checks

A *health check* is a periodic test performed to assess the operational status of each instance within an Auto Scaling group.

It typically involves invoking a predefined endpoint or using a built-in monitoring probe to verify whether an instance:
- Responds correctly.
- Is operational and available.
- Performs within acceptable performance thresholds.

When an instance fails a health check due to degraded performance or unresponsiveness, Auto Scaling can automatically terminate it and launch a replacement instance.

This mechanism ensures that the group remains consistent, available, and self-healing, without requiring manual intervention.

*Key takeaway:* Health checks implement an autonomous feedback loop that maintains reliability and fault tolerance in dynamic cloud environments.

=== Triggers in Auto Scaling Systems

A *trigger* defines the condition under which an Auto Scaling action is executed.

It combines two core elements:

- *CloudWatch Alarm:* continuously monitors a selected performance metric (e.g., CPU utilization, latency, or network throughput) and detects when it crosses a predefined threshold.
- *Auto Scaling Policy:* specifies the corrective action to perform (e.g., launching or terminating instances) when the alarm changes state.

When the alarm reaches the `ALARM` state, the corresponding scaling policy can initiate a scaling activity.

=== CloudWatch Alarm

A *CloudWatch Alarm* is an object that monitors a single metric and changes its state depending on the metric's observed value.

When an alarm changes state, one or more configured actions can be triggered.

To create an alarm, the following parameters must be specified:

- *Metric:* the performance metric to monitor.
- *Threshold:* the value or range used to determine whether the metric is within acceptable limits.
- *Evaluation periods:* the number of consecutive periods used to evaluate the metric before changing the alarm state.

A CloudWatch alarm can have three possible states:

- *OK:* the monitored metric is within the defined threshold.
- *ALARM:* the monitored metric has crossed the defined threshold.
- *INSUFFICIENT_DATA:* the metric is unavailable or there is insufficient data to determine whether the alarm should be in the `OK` or `ALARM` state.

An action can be invoked when an alarm changes state and satisfies the configured evaluation conditions.

=== Auto Scaling Policies: Control Logic for Elasticity

An *Auto Scaling Policy* defines the scaling action that an Auto Scaling group performs in response to monitoring conditions.

It specifies how and by how much the group's capacity should change, for example:
- Adding a fixed number of instances.
- Removing a fixed number of instances.
- Increasing or decreasing capacity by a percentage.
- Adjusting capacity to maintain a target performance metric.

AWS supports several types of scaling policies:

- *Simple Scaling:* applies a single scaling rule with a fixed capacity adjustment.
- *Step Scaling:* applies different capacity adjustments depending on how far a monitored metric exceeds or falls below a threshold.
- *Target Tracking Scaling:* automatically adjusts capacity to maintain a selected metric close to a predefined target.
- *Scheduled Scaling:* changes the desired capacity according to a predefined schedule.

*Key takeaway:* Scaling policies encapsulate the control rules that translate monitoring signals into automated resource reconfiguration.

=== Auto scaling scenarios
#figure(
    image("../images/5/auto_scaling.png", width: 60%),
    caption: "Auto scaling scenarios",
)

==== Fleet Management

*Fleet management* ensures that the EC2 instances belonging to a fleet are performing as expected.

Elastic Load Balancing (ELB) and CloudWatch can monitor the health and performance of EC2 instances. If an instance terminates unexpectedly or becomes unhealthy:

1. The failure is detected through health checks.
2. Auto Scaling identifies the unhealthy instance.
3. The unhealthy instance is terminated.
4. A replacement instance is launched to maintain the desired capacity.

Auto Scaling performs three main functions to automate EC2 fleet management:

- *Monitoring:* continuously monitors the health of running instances.
- *Automatic replacement:* replaces unhealthy or failed instances.
- *Traffic balancing:* cooperates with Elastic Load Balancing to distribute traffic across instances and Availability Zones.

==== Scheduling scaling
*Scheduled scaling* allows us to define scaling actions that occur at specific times, based on predictable workload patterns.
===== Predictable burst
#figure(
    image("../images/5/PB.png", width: 100%),
    caption: "Predictable burst",
)

===== Unpredictable burst


#figure(
    image("../images/5/UPB.png", width: 100%),
    caption: "Unpredictable burst",
)

=== Target Tracking

In *target tracking scaling*, a desired value for a performance metric (e.g., average CPU utilization) is specified as a target.

AWS Auto Scaling automatically adjusts the number of instances to keep the monitored metric as close as possible to that target.

For example, consider an Auto Scaling group with a target CPU utilization of 50%:

- *CPU utilization above 50%:* Auto Scaling launches additional instances to distribute the workload and reduce the average CPU utilization.
- *CPU utilization below 50%:* Auto Scaling can terminate unnecessary instances to reduce infrastructure costs.

The system continuously monitors the metric through CloudWatch and dynamically scales out or scales in to maintain the desired operating point.

Unlike traditional threshold-based scaling, target tracking does not require the user to define separate scale-out and scale-in alarms. AWS manages the underlying alarms and feedback mechanism automatically.

#let importa-pdf() = {
  set page(width: 21cm, height: auto, margin: 0pt)
  set block(spacing: 0pt)

  let taglio-sopra = 2cm
  let taglio-sotto = 1.3cm

  for i in range(1, 7) {
    block(
      width: 100%,
      clip: true,
      breakable: false,
      pad(
        top: -taglio-sopra,
        bottom: -taglio-sotto,
        image("../images/5/T.pdf", page: i, width: 21cm),
      ),
    )
  }
}

#importa-pdf()


=== Cooldown: Stabilizing the Scaling Feedback Loop

A *cooldown period* is a configurable interval following a scaling activity during which Auto Scaling temporarily suspends additional scaling actions for the affected group.

This period allows the system to stabilize and gives monitoring metrics (e.g., CPU utilization and latency) time to reflect the impact of the previous capacity adjustment.

Without sufficient stabilization time, consecutive scaling events could occur before the system reaches equilibrium, potentially causing:

- *Oscillations:* repeated scale-out and scale-in operations.
- *Thrashing:* unnecessary resource reconfiguration and instance creation or termination.
- *Resource waste:* additional infrastructure costs without significant performance improvements.

*Key takeaway:* Cooldown periods help stabilize reactive scaling mechanisms by preventing premature scaling actions.

*Note:* Cooldowns are particularly relevant to simple scaling policies. Target tracking and step scaling use different mechanisms to manage scaling activities and stabilization.

=== Instance Distribution and Balancing Across Multiple Availability Zones

An Auto Scaling group can operate across multiple Availability Zones (AZs) within the same AWS Region.

Auto Scaling attempts to distribute instances evenly among the Availability Zones enabled for the group.

When launching new instances, Auto Scaling generally attempts to use the Availability Zone with the fewest instances.

If launching an instance in that zone fails, it attempts to launch instances in other enabled zones until the operation succeeds.

However, certain operations and conditions can cause an Auto Scaling group to become *unbalanced*, meaning that instances are no longer evenly distributed across the enabled Availability Zones.

To address this situation, Auto Scaling performs *rebalancing activities*, launching or terminating instances as necessary to restore an even distribution across the Availability Zones.