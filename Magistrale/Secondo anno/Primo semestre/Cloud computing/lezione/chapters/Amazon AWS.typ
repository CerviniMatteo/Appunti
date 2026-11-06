#import "@preview/scholia:0.1.0": *
= Amazon AWS

#definition[Amazon Web Services (AWS)][Amazon Web Services (AWS) is a comprehensive and widely adopted cloud platform offering Infrastructure as a Service (IaaS), Platform as a Service (PaaS), and Software as a Service (SaaS) solutions.]

AWS provides a collection of building-block services, designed to work independently but also integrate with each other:
- They share common naming conventions and authentication mechanisms.
- They minimize internal connections and dependencies, allowing services to be combined flexibly.

Every activity in AWS can be performed through web service calls (APIs), such as:
- Starting a server.
- Creating a load balancer.
- Allocating an IP address.
- Attaching a persistent storage volume.
- $dots$

The three fundamental infrastructure services are:
- *EC2 (Elastic Compute Cloud)*: Provides resizable computing capacity through virtual servers (instances) that users can create and manage on demand.
- *S3 (Simple Storage Service)*: Provides scalable object storage for storing and retrieving virtually any amount of data.
- *EBS (Elastic Block Store)*: Provides persistent block-level storage volumes that can be attached to EC2 instances, supporting file systems and databases.

== S3

#definition[Simple Storage Service (S3)][S3 is an object storage service that allows data to be stored and retrieved through web interfaces and APIs (REST).]

Unlike traditional file systems, which organize data hierarchically into directories, object storage uses a flat address space. Each object consists of three components:
1. *Data*: The actual content being stored, such as a file, image, or video.
2. *Metadata*: Descriptive information about the object, such as its name, creation date, and content type.
3. *Unique identifier (key)*: A unique identifier used to retrieve the object without knowing its physical storage location.

Key characteristics:
- Objects can be up to 5 TB in size.
- S3 Standard automatically distributes data across multiple Availability Zones, providing high availability and durability through redundancy.
- Objects can be queried using SQL (e.g., through Amazon Athena) or processed by Big Data solutions.
- Provides high durability (99.999999999% for S3 Standard).
- Useful for backup and recovery, archiving, and disaster recovery.

== EBS

#definition[Elastic Block Store (EBS)][EBS is a block storage service that provides persistent disk volumes for EC2 instances.]

A block store divides data into fixed-size chunks called *blocks*, each identified by an address within a storage volume. The operating system or application can read and write individual blocks, while a file system organizes them into files.

Key characteristics:
- An EBS volume is an addressable disk that can be attached to an EC2 instance within the same Availability Zone.
- Supports HDD and SSD storage types.
- Once attached, the volume can be formatted, mounted, and used like a local disk drive.
- Volumes have a lifetime independent of EC2 instances and can persist even when no instances are running.
- EBS volumes can be detached from one instance and attached to another compatible instance.
- Commonly used for databases, file systems, and applications requiring low-latency block-level access.

== Security Groups

#definition[Security Group][A security group is a virtual stateful firewall that controls inbound and outbound network traffic for EC2 instances.]

Key characteristics:
- Each security group consists of rules specifying protocols, ports, and IP address ranges.
- A security group can be associated with multiple instances, and an instance can have multiple security groups.
- Rules control which incoming and outgoing connections are allowed.
- Security groups are *stateful*: response traffic for an allowed connection is automatically permitted.

For example, allowing TCP traffic on port 443 from any IP address enables incoming HTTPS connections to an instance.

== Other AWS Infrastructure Services

- *Simple Queue Service (SQS)*: Managed message queues that allow application components to communicate asynchronously.
- *Relational Database Service (RDS)*: Managed relational databases, supporting engines such as MySQL and PostgreSQL.
- *DynamoDB*: Managed NoSQL database supporting key-value and document data models, complementing relational solutions such as RDS.
- *ElastiCache*: Managed in-memory caching service that improves application performance by reducing database access.
- *Elastic MapReduce (EMR)*: Managed platform for distributed data processing using frameworks such as Apache Spark.
- *Elastic Load Balancing (ELB)*: Distributes incoming traffic across multiple targets, such as EC2 instances.
- *AWS Lambda*: Executes code in response to events without requiring users to provision or manage servers.

== EC2
#definition[Elastic Compute Cloud (EC2)][EC2 is a web service that provides resizable computing capacity in the cloud through virtual servers (instances).]

=== EC2 Overview

Amazon EC2 implements the *programmable data center* metaphor, also known as *Infrastructure as Code (IaC)*.

It allows users to access multiple Availability Zones across different geographic regions and provision a virtualized data center on demand.

The following resources can be provisioned within seconds:
- Virtual servers (instances).
- Operating system images.
- Firewall rules.
- Load balancers.
- IP addresses.
- Disk storage volumes.

All these resources can be managed programmatically by simply making web service requests to the cloud.

=== Amazon Machine Image (AMI)

We will now introduce the key concepts of *image* and *instance*, which are fundamental to understanding EC2.

==== Amazon Machine Image (AMI)

An *Amazon Machine Image (AMI)* is a template used to launch EC2 instances. It contains:
- The operating system.
- Additional software and application layers, such as database servers, middleware, and web servers.

Other characteristics:
- Prebuilt AMIs can be launched directly.
- AMIs can be customized, shared, or even sold.
- Each AMI has a unique identifier (e.g., `ami-bf5eb9d6`).

==== Instance

An *instance* represents one running copy of an AMI.

- Any number of instances can be launched from the same AMI.
- Each instance is an independent virtual machine.

==== Elastic IP Address

An *Elastic IP Address* is a static public IP address that can be allocated to an AWS account and associated with an EC2 instance.

- Each instance can have at most one Elastic IP address associated with it.
- If an instance fails, the Elastic IP can be remapped to another instance, allowing services to remain reachable through the same IP address.

=== Choosing the Right EC2 Instance

An EC2 instance can run different operating systems, including Linux and Windows Server.

When launching an instance, it is necessary to specify its *instance type*, which determines its computational resources and hardware characteristics.

Modern EC2 instance types specify:
- Number of virtual CPUs (vCPUs).
- Processor model (e.g., Intel Xeon, AMD EPYC, AWS Graviton).
- Processor clock speed.
- Number of physical cores and threads.
- Memory and local storage capacity.

The instance type should be selected according to the computational requirements of the application.

=== Ephemeral Resources

EC2 instances are considered *ephemeral resources*: they are not designed to provide permanent storage of application state.

In case of instance failures, locally stored data and state information may be lost. Therefore, production workloads should implement:

- *Redundancy*: run multiple instances across different Availability Zones.
- *Failover*: automatically replace failed instances.
- *Recovery*: use regular backups and automation scripts.

EC2 instances are particularly suited to *stateless application patterns*, where application state is stored externally rather than on the instance itself.

#figure(
    image("../images/4/EC2_storage.png", width: 50%),
    caption: "EC2 ephemeral instances and persistent resources",
)


The local disk storage included with an EC2 instance is ephemeral.

- Data remains intact when a running instance is rebooted.
- Data is permanently lost when the instance is terminated.

For persistent data storage, AWS provides:
- *Amazon EBS*: persistent block storage.
- *Amazon S3*: persistent object storage.
- *Amazon EFS*: shared file storage.

=== Persistent Resources

*Persistent resources* are resources expected to remain available even in the presence of transient or permanent hardware or software failures.

AWS provides persistence through mechanisms such as:
- Redundancy.
- Automated failover.
- Automatic recovery.

The following EC2-related resources are persistent:
- *Elastic IP Addresses*: static IP addresses that can be reassigned to instances.
- *EBS Volumes*: persistent block storage volumes.
- *Elastic Load Balancers*: distribute incoming traffic across multiple instances.
- *Security Groups*: persistent virtual firewall configurations.
- *AMIs*: stored in Amazon S3 or represented by Amazon EBS snapshots.

=== Elastic Compute Cloud (EC2): Key Takeaways

- Multiple instances can be launched from a set of AMIs.
- Different instance types provide a wide range of memory, processing power, and local disk storage.
- Instances can be launched in any EC2 Region, with a specific Availability Zone selected when needed.
- Each instance can be attached to persistent storage.
- Instances can be associated with multiple Security Groups, which define their network access rules.

#figure(
    image("../images/4/key_service.png", width: 50%),
    caption: "Key AWS services: EC2, S3, and EBS",
)

*Amazon EBS* provides persistent block storage with high reliability and availability.

To use EBS:
1. Create an EBS volume.
2. Attach the volume to an EC2 instance.
3. Use it as persistent storage for the instance.

An EBS volume can be attached to an instance only if both are located in the *same Availability Zone*.

=== Amazon EC2 pricing
The pricing model determines how compute capacity is paid for—and what flexibility you retain.  

#figure(
    image("../images/4/pricing.png", width: 100%),
    caption: "EC2 pricing models",
)

=== The main EC2 purchasing options

#figure(
    image("../images/4/key_service.png", width: 100%),
    caption: "EC2 purchasing options",
)

== Choose by workload characteristics
The right option depends on how predictable the workload is and whether interruptions are acceptable.

#figure(
    image("../images/4/workloads_characteristics.png", width: 100%),
    caption: "Choosing EC2 purchasing options based on workload characteristics",
)

=== How to obtain current prices
#figure(
    image("../images/4/pricing_2.png", width: 100%),
    caption: "How to obtain current EC2 prices",
)