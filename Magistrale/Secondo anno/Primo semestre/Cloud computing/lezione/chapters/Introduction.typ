#import "@preview/scholia:0.1.0": *
= Introduction

  We introduce some basic concepts and definitions related to cloud computing.
== Cloud computing definitions

  We introduce some definitions and concepts related to cloud computing.

 #note[A Cloud is a type of distributed system consisting of:
    - Interconnected and virtualized computers 
    - On-demand provisioning and 
    - Accessible through a network]

#grid(
  columns: (1fr, 0.8fr),
  [The definition of cloud computing is given by the National Institute of Standards and Technology (NIST) as follows:],
  [#figure(
    image("../images/1/NIST.png"),
  )],
)
#definition[Cloud computing ][Cloud computing is a *model* for enabling *convenient, on-demand network access* to a *shared* pool of *configurable computing resources* (e.g., networks, servers, storage, applications, and services) that can be *rapidly provisioned and released with minimal management* effort or service provider 
interaction]

This cloud model promotes availability and is composed of:
#figure(
    image("../images/1/CC.png", width: 70%),
    caption: "Cloud computing model",
)
which are technological, economical, and societal model

== Essential characteristics

- *On-demand self-service*: A consumer can unilaterally provision computing capabilities such as server time and network storage as needed automatically, without (or with little) requiring human interaction with a cloud provider.
- *Broad network access*: Capabilities are available over the network and accessed through standard mechanisms that promote use by heterogeneous thin or thick client platforms (e.g., mobile phones, laptops, and PDAs) as well as other 
traditional or cloud-based software services.
- *Resource pooling*: The provider’s computing resources are pooled to serve multiple consumers using a multi-tenant model, 
with different physical and virtual resources dynamically assigned and reassigned according to consumer 
demand.
- *Rapid elasticity*: 
  - Capabilities can be rapidly and elastically provisioned to quickly scale up; and rapidly released to quickly scale down, automatically.
  - To consumers, the capabilities available for provisioning often appear to be unlimited and can be   purchased in any quantity at any time.
- *Measured service*:
  - Cloud systems automatically control and optimize resource usage by leveraging a metering capability at some level of abstraction appropriate to the type of service. 
  - The metering capability allows for the collection and analysis of resource usage data, which can then be used to bill consumers and optimize the performance of the cloud system.
  - Resource usage can be monitored, controlled, and reported - providing transparency for both the provider and consumer of the service.

Cloud comuting has 2 part of the same coin:
- *Cloud computing is an user experience and a business model*: cloud computing a style of computing in which applications, data, and IT resources are provided as a service to users over the network.
- *Cloud computing is an infrastructure management methodology*: cloud computing is a way of managing large numbers of highly virtualized resources that from a management prospective, they can be automatically aggregated to deliver services.

The cloud shape is often used in network diagrams to represent a "black box" network. The access 
interfaces are known, but not the internal structure.

A cloud is opaque and considered very large and distant.

As in the sky there are different types of clouds so there are different types of services and features
offered in the cloud. 

The internal implementation of these services is opaque.

Clouds may overlap, that is, different models of clouds can be implemented by the same vendor.

Clouds can dynamically change shape. Applications and services in cloud can dynamically adapt.

== Data Center
 #definition[Data center][Buildings hosting thousands of servers that simultaneously support multiple services and applications]

Data centers, must use energy efficiently: ARM processors are often used to reduce energy consumption and operating costs and are built at a large scale to reduce maintenance costs, but not excessively large, to limit the blast radius (the impact of a failure).

Virtualization is extensively used to run multiple applications on shared physical hardware.

To be able to handle the increasing demand for computing resources, data centers must be designed to be highly available and fault-tolerant:
- Power supply: Backup generators to maintain operation during power failures.
- Cooling: Continuous cooling systems to prevent overheating.
- Security: Fire alarms, smoke ventilation, authorized access, video surveillance, access codes, biometric systems, card readers and locked cabinets.
- Networking: High-speed connections within and between data centers, and to the Internet. Optical fiber and dedicated proprietary lines, including intercontinental links, are often used.

#figure(
    image("../images/1/DC.png", width: 70%),
    caption: "Data center components",
)

#definition[Availability Zones (AZs)][An AZ is an isolated data center or group of data centers with independent power and networking infrastructure, limiting the impact of failures in other zones]

Applications can be distributed across multiple AZs to improve availability and fault tolerance.

#definition[Region][A Region is a geographical area containing multiple AZs, typically consisting of geographically close data centers (e.g., Milan).]

#figure(
    image("../images/1/AWS.png"),
    caption: "AWS Regions and Availability Zones",
)

- AZs within a region are interconnected through low-latency networks, enabling communication and coordination between data centers.
- Large cloud providers operate regions worldwide to provide geographical redundancy, fault tolerance and high availability.
- Distributing services across multiple AZs helps maintain service continuity even if one data center experiences a failure.

== Virtual Infrastructure Manager (VIM)

A key challenge cloud providers face in building an infrastructure is managing physical and virtual 
resources, i.e., servers, storage and networks, holistically. 

Resource orchestration must be performed in a way that quickly and dynamically delivers resources to 
users and applications. 

The software tool responsible for the orchestration is called a Virtual Infrastructure Manager (VIM).

This type of software resembles a traditional operating system ("cloud operating system") - but instead of dealing with a single computer, it aggregates resources from multiple computers, presenting a uniform 
view to the user and applications. 

#figure(
    image("../images/1/VIM.png"),
    caption: "Virtual Infrastructure Manager (VIM)",
)

== Service models
#definition[Service model][A service model is, in this scenario, a 
high-level characterization (model) of the cloud that focuses primarily on the services offered and the type of users.

The set of service models defines a possible taxonomy:
- *Infrastructure as a Service (IaaS)*
- *Platform as a Service (PaaS)*
- *Software as a Service (SaaS)*
- *Function as a Service (FaaS)*
]

=== Infrastructure as a Service (IaaS)
The cloud provider offers virtualized computing resources over the Internet. IaaS is the most basic category of cloud computing services. 

With IaaS, you rent IT infrastructure—servers and virtual machines (VMs), storage, networks, operating systems—from a cloud provider on a pay-as-you-go basis.

The capability provided to the consumer (user or application) is to provision: 
- Virtual machines, 
- Storage, 
- Networks
- Other fundamental computing resources

The consumer *can deploy and run arbitrary software on the virtualized resources*, which can include operating systems and applications.

The consumer *does not manage or control the underlying cloud infrastructure*, but has control over operating systems, storage, deployed applications, and possibly limited control of selected networking components.

#figure(
    image("../images/1/EC2.png", width: 70%),
    caption: "Amazon EC2",
)

In IaaS, the cloud provider manages the infrastructure, while the consumer is responsible for managing the operating systems, applications, and data.

#figure(
    image("../images/1/IAAS.png", width: 30%),
    caption: "Infrastructure as a Service (IaaS)",
)

#figure(
    image("../images/1/IAAS2.png", width: 90%),
    caption: "Infrastructure as a Service (IaaS)",
)

==== Resource Management Interface (RMI)

RMI Enables the customer to obtain and manage several types of virtualized resource:
- *Virtual Machine*: IaaS provides the basic virtual machine operations, such as creation, suspension, resumption and termination.
- *Virtual Storage*: IaaS provides the basic virtual storage operations, such as space allocation, space release, data 
writing and data reading.
- *Virtual Network*: IaaS provides the basic virtual network operations, such as IP address allocation, domain name 
registration, connection establishment and bandwidth provision.

It can be application or user oriented:
- Graphical User Interface - GUI
- Application Programming Interface - API

==== System Monitoring Interface
Several types of monitoring metrics :
- *Virtual Machine*: As an IaaS provider, we should be able to monitor some system states of each virtual machine, 
such as CPU loading, memory utilization, IO loading and internal network loading
- *Virtual Storage*: As an IaaS provider, we should be able to monitor some storage states of each virtual storage, such 
as virtual space utilization, data duplication and storage device access bandwidth, …etc.
- *Virtual Network*: As an IaaS provider, we should be able to monitor some network states of each virtual network, 
such as virtual network bandwidth, network connectivity and network load balancing

#figure(
    image("../images/1/SMI.png", width: 100%),
    caption: "Infrastructure as a Service (IaaS)",
)

==== Utility computing

Properties supported by virtualization technique:

- *Manageability and Interoperability*: system control, billing, API
- *Availability and Reliability*: multiple copies of VMs, storage redundancy
- *Scalability and Elasticity*: on demand resource (ex. VMs) provisioning

=== Platform as a Service (PaaS)

PaaS provides a platform for developing, testing, deploying, and managing cloud applications using programming languages and tools supported by the provider.

#figure(
  image("../images/1/azure.png", width: 80%),
  caption: "Microsoft Azure",
)

The consumer does not manage the underlying infrastructure (network, servers, operating systems, and storage), but controls the deployed applications and possibly their hosting environment configurations.

#figure(
  image("../images/1/PAAS2.png", width: 60%),
  caption: "PaaS architecture",
)

#figure(
  image("../images/1/PAAS.png", width: 30%),
  caption: "PaaS model",
)

==== Runtime Environment

The runtime environment allows applications to run without requiring developers to build and maintain the underlying infrastructure.

Main benefits:
- Manageability and interoperability
- Performance and optimization
- Availability and reliability
- Scalability and elasticity

==== PaaS services

- *Programming IDE:* integrated environments to develop, test, and deploy applications.
- *Programming APIs and services:* interfaces and reusable services for application development.
- *Development tools:* built-in profilers, debuggers, and testing environments.

==== System Control Interface

Provides mechanisms to automate and manage cloud resources through two approaches:

- *Policy-based control:* applies rules to make decisions according to requirements, following the principle `if <condition> then <action>`.
- *Workflow-based control:* defines the sequence of steps for installing and configuring resources, enabling efficient provisioning and management.

PaaS abstracts the infrastructure, operating system, and middleware, allowing developers to focus on application development and deployment.

=== Software as a Service (SaaS)

SaaS provides ready-to-use applications running on a cloud infrastructure, accessible from different client devices through a thin client interface, typically a web browser (e.g., web-based email).

The consumer does not manage the underlying infrastructure (network, servers, operating systems, and storage) or individual application capabilities, except for limited user-specific configuration settings.

#figure(
  image("../images/1/netflix.png", width: 60%),
  caption: "Netflix",
)

#figure(
  image("../images/1/SAAS.png", width: 30%),
  caption: "SaaS architecture",
)

==== Enabling Technique: Web Services

Web 2.0 exploits the web as a computing platform by:
- Running interactive applications through web browsers.
- Leveraging device interconnectivity and mobility.
- Increasing user participation and interaction.
- Providing accessibility and portability.

#figure(
  image("../images/1/SAAS2.png", width: 75%),
  caption: "SaaS architecture",
)

==== Provided Services

- *Web-based Applications:* applications delivered through the web, including:
  - *General applications:* office suites, multimedia, and instant messaging.
  - *Business applications:* ERP, CRM, and market trading systems.
  - *Scientific applications:* aerospace and biochemical simulations.
  - *Government applications:* national medical systems and public transportation services.

- *Web Portals:* platforms that combine access to multiple services, such as email, news, stock prices, databases, and entertainment. Enterprise portals can provide a consistent interface, access control, and unified access to different applications and databases.

Some examples are:
- iGoogle
- MSNBC
- Netvibes
- Yahoo!.

SaaS provides finished applications that users can access and customize without managing the underlying infrastructure.

=== SPI model

The SPI model (SaaS, PaaS, IaaS) is the most common classification of the cloud services.

#figure(
  image("../images/1/SPI.png", width: 60%),
  caption: "SPI model",
)

But, be aware that the real cloud is blurry. 

The provider can offer different services at different levels, 
and it is not always easy to classify them.
#figure(
  image("../images/1/SPI2.png", width: 70%),
  caption: "SPI model",
)

== Deployment models

There are four primary cloud models:
- Public Cloud
- Private Cloud
- Community Cloud
- Hybrid Cloud

Differences lie primarily in *the access, size and ownership of published* cloud services.

=== Public Cloud

The cloud infrastructure is made available to the general public and is owned by an organization selling cloud services. Also known as *external cloud* or *multi-tenant cloud*, it is openly accessible.

*Basic characteristics:*
- Homogeneous infrastructure
- Common policies
- Shared resources and multi-tenancy
- Leased or rented infrastructure
- Economies of scale

#figure(
  image("../images/1/public.png", width: 30%),
  caption: "Public Cloud",
)

=== Private Cloud

The cloud infrastructure is operated solely for one organization. It may be managed by the organization itself or by a third party, and may exist on-premises or off-premises.

Also known as *internal cloud*, a private cloud restricts access to consumers belonging to the organization that owns it.

*Basic characteristics:*
- Heterogeneous infrastructure
- Customized and tailored policies
- Dedicated resources
- In-house infrastructure
- End-to-end control

#figure(
  image("../images/1/private.png", width: 30%),
  caption: "Private Cloud",
)


=== Community Cloud

The cloud infrastructure is shared by several organizations belonging to a specific community with common concerns, such as mission, security requirements, policies, and compliance considerations.

Access is typically restricted to members of the community.

*Example:* Universities sharing cloud resources for collaborative research.

#figure(
  image("../images/1/community.png", width: 30%),
  caption: "Community Cloud",
)

=== Hybrid Cloud

The cloud infrastructure combines two or more distinct clouds (private, community, or public) that remain unique entities but are connected through standardized or proprietary technologies enabling data and application portability.

*Example:* A private cloud uses public cloud resources to increase scalability and handle additional workloads when demand rises. This technique is known as *cloud bursting* and can also support load balancing between clouds.

#figure(
  image("../images/1/hybrid.png", width: 70%),
  caption: "Hybrid Cloud",
)
