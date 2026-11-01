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