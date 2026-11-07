#import "@preview/scholia:0.1.0": *
= Azure PaaS

A Platform as a Service (PaaS) is a cloud computing model that provides an integrated environment for developing, deploying, running and managing cloud-based applications, without requiring users to manage the underlying infrastructure.

It is primarily oriented towards software development and operations, providing developers with the necessary tools and services, including:
- Development tools: design tools, development frameworks, middleware and APIs.
- Built-in services: data storage, databases, caching and email services.
- Programming language support: typically supports multiple languages, such as Python, Java, C\# and Scala.
- Application deployment: users can deploy their applications directly onto the cloud infrastructure through the provided platform.
The cloud provider manages the underlying infrastructure, including servers, storage, networking and operating systems. The user does not manage or control this infrastructure but retains control over the deployed applications and, possibly, their hosting environment configurations.

Microsoft Azure PaaS is an example of this model, offering a collection of cloud services and tools to build, deploy and manage applications. It includes web and mobile application hosting, API management, databases, development frameworks and serverless computing services.

The main advantage of PaaS is that developers can focus on application logic and functionality, while the cloud provider handles infrastructure provisioning, maintenance and management.

== Main services belonging to PaaS
=== Platform as a Service (PaaS) – Advanced Concepts and Azure

PaaS provides an integrated environment for application development, deployment, execution and management. Its main purpose is to abstract infrastructure complexity, allowing developers to focus on application logic rather than server administration.

=== PaaS Services and Runtime Environment

A PaaS platform provides several categories of services:
- Application development and execution services: support the creation, deployment and execution of applications.
- Integrated lifecycle services: support the entire software development lifecycle, including building, testing, deployment and version management.
- Workload management services: manage application execution, resource allocation, scaling and workload distribution.
- Data management services: provide storage, databases and other mechanisms for managing application data.
Runtime Environment

The runtime environment is the collection of software services available within the PaaS platform. It provides the functionalities required to execute applications and interact with cloud resources.

Developers interact with this environment through a Programming IDE (Integrated Development Environment), which should:
- Integrate all the functionalities supported by the underlying runtime environment.
- Provide development tools such as profilers, debuggers and testing environments.
- Support the programming APIs exposed by the cloud provider.
Although programming APIs may differ between cloud providers, some common operations are generally available, particularly those related to computation, storage and communication resources.

=== Traditional Development vs PaaS

Traditional development environment

In a traditional environment, developers must manually create and configure the infrastructure before starting application development. This typically involves:
1. Acquiring and provisioning servers.
2. Installing and configuring operating systems, runtime environments and databases.
3. Creating and configuring a source control repository (configuration management), such as Git.
4. Moving or copying existing code into the environment.
5. Deploying, testing and running the developed application.
One of the main challenges is building a proper replica of the production environment, ensuring that development and testing environments behave consistently with the actual operational environment.

=== The shift introduced by PaaS

PaaS eliminates most of these infrastructure management tasks. Developers no longer need to worry about installing, configuring and operating servers, runtime environments or databases.

Instead, they can focus on application development, version management and application configuration.

PaaS supports developers through:
- Development services: provide build, test and software repository functionalities.
- Runtime services: provide containers or sandboxes in which applications can execute and scale.

#figure(
    image("../images/6/paas.png", width: 50%),
    caption: "PaaS abstracts infrastructure management and provides an integrated environment for application development, deployment and execution.",
)

It also allows developers to test workload spikes by letting applications automatically acquire additional resources when needed, which can subsequently be released when demand decreases. Different workload patterns can be generated to evaluate application behavior under varying conditions.

Impact on the application lifecycle

PaaS makes the application lifecycle more agile by supporting continuous development and deployment:
- Faster and safer application deployment.
- Greater visibility into the state of the software across the organization.
- Improved collaboration among development team members, even in geographically distributed teams.
- Developers and testers can interact with the same hosted application and runtime environment used by operators.
The overall goal is to make the development and deployment workflow:
- Repeatable: the same process can be executed consistently.
- Reliable: reducing errors and unexpected failures.
- Predictable: producing consistent results.
- Fast: reducing the development and deployment cycle time.

#figure(
    image("../images/6/paas2.png", width: 50%),
    caption: "PaaS offered services.",
)

==  Azure Application Execution: Web Roles and Worker Roles

Azure App Service is a fully managed PaaS environment for deploying and running web applications. Developers deploy their applications without having to manage servers or operating systems.

Applications execute in managed environments, isolated from one another through sandboxing. The platform handles infrastructure management, deployment and scaling.

In Azure's role-based execution model, two main types of roles are distinguished: Web Roles and Worker Roles.

=== Web Role – Frontend execution

A Web Role is an execution environment designed to host web applications and expose HTTP/HTTPS endpoints. It represents the frontend tier of a cloud application.

Each Web Role instance:
- Runs in an isolated, platform-managed virtual machine.
- Can host multiple web applications or services developed using technologies such as ASP.NET, Java, Python, PHP or Node.js.
- Is integrated with Azure's load balancer, which distributes incoming traffic across multiple instances.
- Can scale out dynamically according to workload demand, for example based on CPU utilization or request rate.
- Is stateless by design: persistent application state must be stored externally, for example in Azure Storage, Redis or SQL Database.
Azure manages the underlying IIS environment (when applicable), server provisioning, updates, load balancing and availability.

=== Worker Role – Backend execution

A Worker Role is a background processing component designed to execute asynchronous or long-running tasks independently of direct user interaction. It represents the backend execution tier.

Each Worker Role instance:
- Runs in an isolated, managed virtual machine.
- Typically receives tasks through a message queue or Service Bus.
- Handles resource-intensive operations, such as data transformation, batch computation and integration tasks.
- Can be scaled independently of Web Roles, allowing resources to be allocated according to the workload.
- Is stateless by design: persistent data must be stored externally, for example in Azure Blob Storage, Table Storage or SQL Database.
=== Communication between roles

Both roles run inside Azure Cloud Services, which are composed of one or more VMs.

However, these VMs are not directly exposed to the user — they are abstracted and orchestrated by the
platform to behave as PaaS components:
- You do not manage the VM’s operating system, networking, or runtime configuration — Azure takes care of:
  - Deployment
  - Patching
  - Scaling 
  - Fault recovery
  - Load balancing.
- What you deploy is your role package: 
  - An application bundle containing your code, configuration, security, and any required startup tasks.
  - Azure’s fabric controller then places it into a VM instance.
- The VM can be recycled or replaced by the platform at any time (for updates or scaling), which is why roles must be stateless and store persistent data externally.

#note[Web Roles and Worker Roles belong to Azure Cloud Services (role-based PaaS), not to the modern Azure App Service product. Both are Azure PaaS offerings, but they use different execution models.]

#figure(
    image("../images/6/roles.png", width: 30%),
    caption: "Roles communication.",
)

Web Roles and Worker Roles are generally decoupled through a message queue or a Service Bus (which can also support publish-subscribe communication).

For example, when a user requests a report:
+ The Web Role receives the HTTP request.
+ It places a message in a queue describing the requested operation.
+ A Worker Role retrieves the message and generates the report.
+ The result is stored in an external storage service and can subsequently be retrieved by the Web Role.
This architecture separates frontend request handling from backend processing, improving scalability and workload management.

A load balancer distributes incoming requests among multiple Web Role instances, while multiple Worker Role instances can process queued tasks concurrently.

==  Automatic Scaling and Workload Management

PaaS platforms can automatically adjust the number of application instances according to workload demand.

Scaling refers to changing the amount of resources allocated to an application:
- Scale out: increase the number of instances to handle higher workloads.
- Scale in: decrease the number of instances when demand falls.
Azure Auto Scaling Application Block

The Azure Auto Scaling Application Block provides mechanisms for automatically adjusting the number of deployed instances according to predefined scaling policies.

#figure(
    image("../images/6/auto_Scale.png", width: 45%),
    caption: "Azure auto scale architecture ",
)

It supports different types of scaling rules:
- Constraint rules: define minimum and maximum bounds on the number of instances of a particular role.
- Reactive rules: dynamically trigger scaling actions in response to monitored metrics, such as CPU utilization, queue length or request rate.
Additional mechanisms include:
- Scaling Groups: allow multiple roles to share common scaling rules and thresholds.
- Throttling Actions: temporarily limit workload intensity when the system cannot handle incoming demand.
- Stabilizer (Cooldown Period): introduces a minimum waiting period between scaling actions (typically 20 minutes in the described mechanism), preventing frequent scale-out and scale-in oscillations.

#definition[Throttling][Throttlingis a protective mechanism that limits the rate at which clients or workloads can consume system resources when capacity is under stress.]

Its purpose is to prevent overload and resource exhaustion while maintaining system stability and availability.

#figure(
    image("../images/6/throtling.png", width: 70%),
    caption: "Throttling mechanism.",
)

Key mechanisms include:
- Rate limits and quotas: define the maximum number of operations allowed within a time window, such as requests per second or API calls per minute.
- Rejecting or delaying requests: excess requests can be rejected (for example, with HTTP 429 – Too Many Requests) or queued for later processing.
- Graceful degradation: nonessential operations can be slowed down or temporarily disabled to preserve critical functionality.
- Integration with auto-scaling: throttling acts as a temporary buffer until additional resources become available.
- Per-user or per-tenant limits: prevent a single user or tenant from monopolizing shared resources.
== Azure Storage Services

Cloud applications need persistent storage because application instances are stateless and their local storage should not be considered permanent.

Azure provides different storage mechanisms depending on the type of data and access requirements.

#figure(
    image("../images/6/storage.png", width: 50%),
    caption: "Azure Storage Services.",
)

The main storage types are:
- Blobs: store named files and binary objects together with their metadata.
- Tables: provide lightly structured storage based on entities and properties.
- Queues: provide reliable message storage and delivery, allowing different application components to communicate asynchronously.
=== Azure Blob Storage

BLOB stands for Binary Large Object. Blob Storage is designed to store large amounts of unstructured data, including binary files, images, videos and text documents.

#figure(
    image("../images/6/bloob.png", width: 40%),
    caption: "Azure Blob Storage.",
)

Main characteristics:
- Provides a simple interface for storing objects identified by names, together with associated metadata.
- Acts as a distributed storage service.
- Offers scalability and high availability.
- Data is distributed across multiple servers and replicated, typically at least three times, to improve durability and availability.
Blobs are organized into containers, which provide a logical grouping of stored objects.

#figure(
    image("../images/6/blob2.png", width: 60%),
    caption: "Azure Blob Storage containers.",
)

=== Azure Table Storage

Azure Table Storage is a NoSQL storage service based on a key-value model with a flexible schema. Unlike a relational database (RDBMS), it does not support traditional relationships between entities.

Main characteristics:
- Stores data as entities containing a collection of properties.
- Each entity can contain up to 255 properties and have a maximum size of 1 MB.
- Does not require a fixed schema: different entities can have different properties.
- Does not support relational constraints or traditional joins.
Each entity has three mandatory properties:
- PartitionKey: identifies the partition to which the entity belongs.
- RowKey: uniquely identifies the entity within its partition.
- Timestamp: records the entity's last modification time.
The combination of PartitionKey and RowKey uniquely identifies an entity. The same RowKey can therefore be used in different partitions.

PartitionKey and RowKey are the two indexed key properties and also determine how entities are organized and ordered.

Table Storage provides strong consistency: after a successful update, subsequent reads observe the latest committed version.

It can be accessed using SDKs for several programming languages, including .NET, Java, C++, Node.js, PHP, Ruby and Python.
=== Azure SQL Database
Azure SQL Database provides a managed SQL Server relational database service in the cloud.

It offers a familiar development model based on SQL Server while eliminating much of the administrative overhead associated with managing database infrastructure.

Main characteristics:
- Fully managed service: Azure handles maintenance, patching, backups and database updates.
- High availability: designed to provide high availability, with service-level agreements depending on the selected configuration.
- Infrastructure management: users do not need to manage the underlying hardware or operating system.
- Deployment options: offers different service tiers and purchasing models, including provisioned and serverless compute.
- Scalability: resources can be adjusted according to application requirements.
- Pay-as-you-grow: costs depend on the selected service configuration and resource consumption.

=== Azure Cosmos DB
Azure Cosmos DB is a fully managed, globally distributed and highly scalable NoSQL database service designed for modern cloud applications.

Its main characteristics include:
- Schema-free data model: supports flexible JSON document storage without requiring a predefined relational schema.
- Multi-model support: provides different data models and APIs, including document, key-value, graph and column-family approaches.
- Automatic indexing: automatically indexes data to simplify and accelerate queries.
- Multi-document transactions: supports transactional operations within defined transactional boundaries.
- Tunable performance: allows developers to configure consistency and performance according to application requirements.
- Low latency: designed for very fast reads and writes, with single-digit millisecond latency targets under suitable configurations.
- Global distribution: allows data to be replicated across multiple geographic regions.
Cosmos DB is designed with a cloud-first approach, providing scalability, availability and globally distributed access.

== Business Value of PaaS

Adopting PaaS provides several business advantages:
- Cost reduction: reduces costs associated with servers, storage, networking, platform maintenance and support personnel.
- Faster time-to-market: applications can be developed and deployed more quickly without requiring significant upfront infrastructure investments or planning.
- Flexibility and agility: developers can rapidly modify, test and deploy applications.
- Scalability of investment: organizations can expand their infrastructure and resource consumption as business needs grow, rather than investing in large amounts of hardware in advance.
- Improved productivity: developers can concentrate on application functionality instead of infrastructure administration.
== PaaS Limitations and Vendor Lock-in

Despite its advantages, PaaS also introduces some challenges.

Unsupported tools and technologies

Developers may be restricted to the programming languages, frameworks, APIs and development tools supported by the chosen platform. Adopting tools that are not supported by the PaaS provider can therefore become difficult.

#definition[Vendor lock-in][Vendor lock-in occurs when an application becomes strongly dependent on a specific cloud provider's technologies, APIs, services or runtime environment.]

As a consequence, migrating the application to another provider can be difficult, expensive and time-consuming.

Strategies to limit vendor lock-in:
- Standard programming and execution frameworks: choose cloud platforms that support widely adopted languages, frameworks and technologies.
- Standardized APIs: encourage the use of common interfaces across different cloud providers. Cloud Foundry is an example of an initiative aimed at providing a standardized application platform.
- Multi-cloud development: adopt approaches and architectures that allow applications to be developed, deployed and operated across multiple cloud providers.
The overall objective is to benefit from PaaS services while maintaining portability and reducing dependency on a single provider.

== Overall recap

 PaaS abstracts infrastructure management and provides developers with an integrated environment covering the entire application lifecycle. 
 
 It offers development tools, runtime environments, workload management, automatic scaling and managed storage services.
 
 Azure provides examples of these capabilities through its application hosting, role-based execution and storage services. 
 
 The main benefits are reduced costs, faster development and deployment, and greater scalability, while the main challenges concern technological restrictions and vendor lock-in.