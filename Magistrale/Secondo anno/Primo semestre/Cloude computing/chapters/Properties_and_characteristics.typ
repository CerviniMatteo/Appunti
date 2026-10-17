#import "@preview/scholia:0.1.0": *
= Properties and characteristics

#note[Cloud computing is a paradigm of computing, a new way of
thinking about IT industry but not any specific technology.

Central ideas:
- Utility Computing
- SOA - Service Oriented Architecture
- SLA - Service Level Agreement]

Enabling techniques:
- Virtualization
- Parallelized and distributed computing
- Service-oriented computing
- Autonomic Computing 

#definition[Utility Computing][Utility Computing is a computing model in which computing resources—such as processing power, storage,
and networking—are provided to users as metered services, similar to traditional public utilities like electricity,
water, or gas.]

#note[Users do not own or manage the underlying hardware or infrastructure. Instead, they access computational resources on demand and pay only for the amount they actually consume.]

In utility computing:
- Users do not care about *how* the work is done: Instead, they only concern about what they can get
- Users do not care about *what* the provider does: Instead, they only concern about the quality of service
- Users *do not own* the physical infrastructure: Instead, they only pay per usage

The only relative things they care about is the  *quality of service* (QoS) they can get from the provider. 

It is a model for *Service Provisioning*:
- Service provider makes computing resources and infrastructure management
available to the customer as needed, and charges them for specific usage
rather than a flat rate.
- The utility model aims to provide a cost-effective and efficient way to use computing resources.
- The utility model also aims to maximize the efficient use of resources (provider side) and/or minimize associated costs (provider and user).
- Virtualization helps a lot in this task


#definition[Service Oriented Architecture][Service Oriented Architecture (SOA) is essentially a collection of services which communicate with each other.

Provide a loosely-coupled suite of services that can be used within multiple business domains]

#definition[Quality of Service][QoS (in the cloud context) denotes the levels of performance, reliability, and availability offered by the platform or
infrastructure that hosts a reference application
It is about how a certain functionality is delivered]

#definition[Service Level Agreement][A service-level agreement (SLA) is a contract between a service provider and a customer that specifies, usually in
measurable terms (QoS), what level of service the provider will furnish.

Defines the non-functional characteristics guaranteed by the service.

An SLA includes several SLOs (Service Level Objectives) that define the quality of service to be guaranteed through specific metrics called Service Level Indicators.]

#figure(
    image("../images/2/SLA.png", width: 50%),
    caption: "Cloud based Service Level Agreement",
)

The key properties of cloud computing are scalability, elasticity, availability, reliability, performance, optimization, accessibility, portability, manageability, and interoperability.
#figure(
    image("../images/2/utility_component.png", width: 50%),
    caption: "Utility Computing",
)

== Scalability & Elasticity

Scalability and elasticity describe the ability of a cloud system to adapt its computing resources to workload requirements.

#definition[Scalability][*Scalability* is the ability of a system, network, or process to handle increasing amounts of work gracefully or to be enlarged to accommodate growing demand.]
#definition[Elasticity][*Elasticity* is the ability to dynamically adapt resource allocation to workload variations through automated actions.]

Scalability concerns the ability to handle increased workloads, while elasticity enables resources to be dynamically increased or decreased according to actual demand.

These properties are achieved through *dynamic provisioning*.

=== Scaling

Scaling can be implemented through two approaches:
- #grid(
  columns: (1fr, 1fr),
  [*Vertical scaling (scale-up and scale-down):* increasing or decreasing the computing capacity of a single server by using more or less powerful resources.
  - Simple resource management with reasonable management overhead.
  - May require human intervention.
  - A single server can become a single point of failure (SPOF).],
  [#figure(
    image("../images/2/SUP.png", width: 30%),
  )],
)

- #grid(
  columns: (1fr, 0.9fr),
  [*Horizontal scaling (scale-out and scale-in):* adding or removing computing resources, such as servers.
  - Supports redundancy and failover, allowing another node to take over when one fails.
  - Can be fully automated, especially in cloud environments.
  - Increases management complexity as the number of resources grows.],
  [#figure(
    image("../images/2/SH.png", width: 100%),
  )],
)

=== Traditional Provisioning

In traditional computing, organizations allocate resources based on forecasts of system utilization and maximum expected demand.

Two common problems arise:

- *Under-provisioning:* demand exceeds available capacity, causing performance degradation, service failures, loss of users, and loss of revenue.
- *Over-provisioning:* organizations overestimate utilization to ensure they can handle peak loads.

#figure(
    image("../images/2/DP2.png", width: 80%),
    caption: "Dynamic Provisioning in Cloud Computing",
)

The traditional provisioning model maintains a fixed capacity level designed to handle maximum expected demand, even when actual utilization is much lower.


#figure(
    image("../images/2/TP.png", width: 70%),
    caption: "Traditional Provisioning in Cloud Computing",
)

The capacity line remains fixed, while the demand curve fluctuates over time. The gap between capacity and actual demand represents unused resources.

Disadvantages:
- Low average utilization, because resources remain idle during non-peak periods.
- Higher operational costs, because organizations pay to maintain capacity that is not used most of the time.
- Capital inefficiency, because significant infrastructure investments may deliver a poor return on investment.
- Inflexibility, because capacity depends on imperfect forecasts and cannot easily adapt to unexpected demand variations.

Organizations may therefore experience both over-provisioning, which wastes resources, and under-provisioning, which can compromise service quality.

=== Dynamic Provisioning


Dynamic provisioning describes a networked computing environment in which computing instances and resources are provisioned or deployed through an administrative console or client application.

#figure(
    image("../images/2/DP.png", width: 50%),
    caption: "Dynamic Provisioning in Cloud Computing",
)

Provisioning can be governed by rules that automate resource allocation and removal according to workload requirements. An example is Amazon Auto Scaling Groups.

Dynamic provisioning enables cloud resources to adapt to actual demand, implementing elasticity and reducing the need to maintain fixed infrastructure capacity.

Cloud computing enables resources to be provisioned dynamically in response to actual demand patterns.

Dynamic provisioning can accommodate:

- *Seasonal demand variations:* predictable cycles, such as holiday shopping periods or tax season.
- *Industry-specific demand variations:* changes related to particular industries and business cycles.
- *Unexpected demand spikes:* extraordinary events, such as viral content or flash sales.

#figure(
    image("../images/2/DP3.png", width: 80%),
    caption: "Dynamic Provisioning in Cloud Computing",
)

With dynamic provisioning, capacity increases when demand rises and decreases when demand falls. Automated scaling allows provisioned capacity to follow the demand curve more closely, reducing the amount of unused resources.

Unlike traditional provisioning, dynamic provisioning reduces the need to commit to fixed infrastructure capacity based on imperfect forecasts. It also converts part of the initial capital investment into variable operational expenditure.

#figure(
    image("../images/2/DP4.png", width: 70%),
    caption: "Dynamic Provisioning in Cloud Computing",
)

- *Reduced under-provisioning:* resources can be added to accommodate increasing demand, subject to available capacity and scaling limits.
- *Reduced over-provisioning:* resources can be released when demand decreases, minimizing unused capacity.
- *Reduced initial investments:* organizations do not need to purchase all the infrastructure in advance.
- *Improved performance:* resource allocation can adapt to changing workloads.
- *Cost efficiency:* users pay for the resources they consume rather than maintaining permanently oversized infrastructure.

#figure(
    image("../images/2/DP5.png", width: 70%),
    caption: "Dynamic Provisioning in Cloud Computing",
)

== Availability & Reliability

Availability and reliability are related properties that describe different aspects of system dependability.

#definition[Availability][*Availability* is the proportion of time a system is functioning and accessible. It can be expressed as 100% minus unavailability.]

  $ A = 1-U $

  where \(A\) is availability and \(U\) is unavailability, expressed as proportions.

  Cloud infrastructure typically aims to provide high availability. For example, a *five nines* system provides 99.999% availability, corresponding statistically to approximately 5.26 minutes of downtime per year.

#definition[Reliability][*Reliability* is the ability of a system to perform its required functions under stated conditions for a specified period of time.]

These properties can be supported by fault-tolerant systems, system resilience, disaster recovery, and security mechanisms.

=== Fault Tolerance

Fault tolerance is the property that enables a system to continue operating properly when some of its components fail.

If the quality of operation decreases, the degradation should be proportional to the severity of the failure. A poorly designed system, by contrast, may experience a complete breakdown even when only a minor component fails.

Four basic actions support fault tolerance:

- *No single point of failure:* avoid components whose failure would stop the entire system.
- *Fault detection:* identify components that have failed or are behaving abnormally.
- *Fault containment:* prevent failures from propagating to other components.
- *Reversion modes:* provide alternative operating modes when normal operation cannot be maintained.

These mechanisms can be implemented at the cloud infrastructure level, while cloud services can also help application designers implement fault tolerance at the application level.

=== Single Point of Failure (SPOF)

A single point of failure is a component whose failure causes the entire system or application to stop working.

Preventing SPOFs requires the preventive identification of critical components whose malfunction could cause a complete system failure.

Replication and redundancy can help prevent this problem. Cloud platforms provide tools for replicating services and resources, including during the repair or replacement of failed components.

=== Fault Detection and Isolation (FDI)

Fault Detection and Isolation (FDI) is a field of control engineering concerned with monitoring a system, identifying when a fault has occurred, and determining its type and location.

When a failure occurs, the system should isolate the faulty component to prevent its abnormal or unexpected behavior from affecting other components.

The main actions are:

- Detect the failure.
- Identify the faulty component and the nature of the fault.
- Isolate or terminate the failing component.
- Prevent the failure from propagating to other components.

In cloud environments, faulty components can often be identified, isolated, and terminated automatically.

=== System Resilience

Resilience is the ability of a system to provide and maintain an acceptable level of service in the presence of faults and other challenges.

It also concerns the system's ability to return to its normal operating state after a disruption. If a failure takes a system offline, a highly resilient system restores its functionality as quickly as possible.

Examples of situations requiring resilience include:

- A power plant or data center losing power for two days.
- A critical service becoming unavailable because of database corruption.
- A business needing to recover its operations after a major infrastructure failure.

Fault tolerance focuses on continuing operation despite component failures, while resilience also emphasizes recovery after disruptive events.

=== Disaster Recovery

Disaster recovery consists of the policies and procedures used to prepare for disasters and restore systems and data after a disruptive event.

Common strategies include:

- *Backup:* create copies of data at regular intervals.
- *Off-site backup:* store copies at a separate location to protect against local disasters.
- *Data replication:* replicate data to an off-site location.
- *System replication:* replicate an entire system to enable recovery.

Preparation measures may include:

- Local mirror systems.
- Surge protectors.
- Uninterruptible Power Supplies (UPS).

Disaster recovery procedures must also define how the recovery process will be executed after a disaster.

=== System Security

Cloud security is a subdomain of computer security, network security, and, more broadly, information security.

It encompasses the policies, technologies, and controls used to protect cloud data, applications, and associated infrastructure.

Important security and privacy issues include:

- *Data protection:* data belonging to one customer must be properly segregated from that of other customers.
- *Identity management:* organizations use identity management systems to control access to information and computing resources.
- *Application security:* cloud providers should ensure that applications offered as services are protected against security vulnerabilities.
- *Privacy:* sensitive data must be protected, masked where appropriate, and accessible in its entirety only to authorized users.

== Manageability & Interoperability

Manageability and interoperability describe the ability to control cloud systems and integrate them with heterogeneous systems.

#definition[Manageability][*Manageability* is the ability of a system to be controlled through self-management mechanisms or techniques that facilitate external control. It includes the enterprise-wide administration of cloud computing systems.]
#definition[Interoperability][*Interoperability* is the ability of a product or system to work with other products or systems, present or future, without being restricted to a particular implementation.]

Enabling mechanisms include:

- Open interfaces and standards.
- Open access.
- Web-based interfaces.
- Virtualization.
- System state monitoring.
- Automated system control.

These mechanisms help administrators manage cloud infrastructure and integrate heterogeneous applications and services.

=== System Monitoring

A system monitor is a process within a distributed system that collects and stores information about system state.

Cloud monitoring can include:

- Physical and virtual hardware state.
- Resource performance and utilization metrics.
- Network access patterns.
- System logs.
- Other operational and performance information.

Monitoring supports system management, fault detection, performance optimization, and resource usage tracking.

=== Billing System

Cloud users pay according to the resources and services they consume.

The cloud provider must determine the prices of available services and record each user's resource consumption to calculate the corresponding charges.

The billing process involves:

- Defining the prices of cloud services and resources.
- Recording resource and service usage for each user.
- Collecting usage information through the monitoring system.
- Automatically calculating the total amount owed by each user.
- Generating charges and processing payments through the relevant payment system.

Monitoring therefore provides the usage information needed for usage-based billing.

=== Load Balancing

Load balancing is a technique for distributing workloads across two or more resources, such as computers, network links, CPUs, or storage devices.

Its objectives are to achieve optimal resource utilization, maximize throughput, minimize response times, and avoid overload.

Load balancing can provide the following benefits:

- Improved resource utilization.
- Improved system performance.
- Increased throughput and reduced response times.
- Improved energy efficiency.
- Reduced risk of overloading individual resources.

Load balancing can also contribute to availability by redirecting requests to healthy resources when a component becomes unavailable.

== Accessibility & Portability

#definition[Accessibility][*Accessibility* refers to the ability to access and use cloud resources and services from anywhere, at any time, and from different devices.]

#definition[Portability][*Portability* is the ability to move data and applications across different environments, such as cloud providers or platforms.]

These properties are supported by standard interfaces, compatible formats, and mechanisms that facilitate data and application migration.

== Performance & Optimization

#definition[Performance][*Performance* refers to the ability of a cloud system to provide high performance and responsiveness for applications and services.]

#definition[Optimization][*Optimization* is the process of improving system performance and resource utilization while minimizing resource consumption and costs.]

These properties can be achieved through resource monitoring, dynamic provisioning, and load balancing.

== Economy at the Time of Cloud Computing

Several economic aspects must be considered when evaluating cloud computing.

- *Pay-as-you-go:* users pay for the resources they consume, avoiding the need for large upfront infrastructure investments.
- *CAPEX to OPEX:* cloud computing shifts part of the expenditure from Capital Expenditure (CAPEX), associated with purchasing infrastructure, to Operational Expenditure (OPEX), associated with using cloud services.
- *Elasticity and risk transfer:* dynamic resource allocation reduces the risk of incorrect infrastructure sizing. The provider manages the underlying infrastructure, although customers retain responsibility for their own applications, configurations, and data.
- *Economies of scale:* both providers and users can benefit from lower costs per unit of computing resources.
- *Infrastructure efficiency:* large data centers reduce the per-unit costs of computing, storage, networking, electricity, cooling, and physical space.
- *Cost advantages:* providers can pass some of these savings to users through competitive pricing that small and medium-sized organizations may struggle to achieve independently.
- *Expertise pooling:* organizations gain access to specialized skills, best practices, and advanced technologies without having to build all the required internal capabilities.