#import "@preview/scholia:0.1.0": *
= Serverless Computing

#figure(
    image("../images/5/SC.png", width: 60%),
    caption: "Serverless Computing",
)

#definition[Serverless computing][Serverless computing is a cloud computing execution model where the cloud provider dynamically manages the allocation and provisioning of servers. In this model, developers can build and run applications without having to manage the underlying infrastructure.]

== What Is Serverless Computing?

Serverless Computing represents the logical evolution of compute resource abstraction, reducing the responsibility of developers for managing the underlying infrastructure.

It can be understood by comparing three cloud computing service models:

- *IaaS (Infrastructure as a Service)*: provides virtual servers in the Cloud. These are essentially bare machines, where the user is responsible for managing the operating system, runtime environment and applications.
- *PaaS (Platform as a Service)*: provides virtual application platforms (e.g., Python Flask, Node.js Express and Java Spring Boot).
  - Removes the need to manage the Operating System.
  - Developers still need to manage application scalability and package the complete application for deployment.
  - Does not provide sufficient automation for efficiently running a large number of microservices.
  - Container orchestration platforms such as Kubernetes, Docker Swarm and OpenShift can be used to manage and orchestrate containerized applications.
- *Serverless Computing*: pushes compute resource abstraction to its logical conclusion. Developers focus on application logic, while the cloud provider manages the underlying infrastructure, resource allocation and execution environment.

#figure(
    image("../images/5/evolution.png", width: 60%),
    caption: "Evolution of Compute Resource Abstraction",
)

== Core Components of Serverless Architecture

Serverless architecture is generally based on two main components: Backend as a Service (BaaS) and Functions as a Service (FaaS).

=== BaaS – Backend as a Service

The term *Serverless* was initially used to describe applications that significantly or entirely rely on third-party, cloud-hosted services to manage server-side logic and application state.

Typical examples include:

1. *Cloud databases and message brokers*: provide data storage and communication services (e.g., Parse and Firebase).
2. *Authentication services*: provide user authentication and identity management (e.g., Auth0 and AWS Cognito).

These services were previously known as *(Mobile) Backend as a Service (BaaS)* because they were initially used primarily to provide backend functionality for mobile applications.

==== Traditional Backend vs. BaaS

The two approaches differ in how backend functionality is developed, deployed and managed.

- *Traditional approach*: developers build, deploy and manage their own backend services.
- *BaaS approach*: developers compose their applications using ready-to-use backend services provided and managed by a cloud provider.

#table(
  columns: (1.2fr, 2fr, 2fr),
   stroke: none,
  table.hline(),
  [*Aspect*], [*Traditional Approach*], [*BaaS*],
  table.hline(),
  [Backend], [Developed by the application developer], [Functionality provided by the cloud provider],
  [Infrastructure], [Must be configured and managed, at least partially], [Managed by the provider],
  [Deployment], [Requires backend deployment], [Not required for BaaS services],
  [Scaling], [Must be configured or delegated to the platform], [Managed by the provider],
  [Database], [Must be implemented or integrated], [Available as a service],
  [Authentication], [Must be implemented or integrated], [Available as a service],
  [Control], [High], [Depends on the features provided],
  [Portability], [Generally higher], [Potential vendor dependency],
  table.hline()
)

==== Advantages and Disadvantages of BaaS

*Advantages (Pros)*

- *Reduced Development Effort*: developers can reuse ready-to-use backend services instead of implementing them from scratch.
- *Reduced Infrastructure Management*: the provider manages the underlying infrastructure.
- *Scalability*: services can scale according to application demand, with less manual configuration.
- *Faster Time to Market*: applications can be developed and released more quickly.

*Disadvantages (Cons)*

- *Limited Control*: developers have less control over the implementation and configuration of backend services.
- *Vendor Lock-in*: applications may become dependent on the provider's specific APIs, technologies and features, making migration more difficult.
- *Security*: applications rely on the provider's security practices and data protection policies.
- *Cost*: expenses may increase as usage grows and depend on the provider's pricing model.

=== FaaS – Functions as a Service

Serverless can also refer to applications where server-side logic is still written by the application developer, but, unlike traditional architectures, it is executed through small, independent functions running in compute containers.

This model is known as *Functions as a Service (FaaS)*.

These functions and their execution containers are usually characterized by three properties:

- *Event-triggered*: functions are executed in response to specific events, such as an HTTP request, a database update or a message arriving in a queue.
- *Ephemeral*: execution environments are typically short-lived and may exist only for a single invocation, although providers can reuse them across multiple invocations.
- *Fully managed*: the underlying execution infrastructure is managed by a third party, generally the cloud provider. Developers do not need to provision or maintain servers.

The developer therefore focuses on implementing individual functions, while the provider handles their execution, resource allocation and infrastructure management.

#figure(
    image("../images/5/faas.png", width: 80%),
    caption: "Functions as a Service (FaaS)",
)

==== FaaS architecture

#figure(
    image("../images/5/faas_architecture.png", width: 100%),
    caption: "Functions as a Service (FaaS)",
)

==== Synchronous path
#figure(
    image("../images/5/SC_2.png", width: 100%),
    caption: "Synchronous path",
)

==== Asynchronous path

#figure(
    image("../images/5/ASC.png", width: 100%),
    caption: "Asynchronous path",
)


==== Fast deployment and scaling
Our goal is making app development and devOPS
dramatically faster, cheaper, easier

If we use cloud infrastructure, we can achieve significant cost savings.


#figure(
    image("../images/5/fast.png", width: 60%),
    caption: "Fast deployment and scaling",
)

=== BaaS + FaaS = Serverless

A serverless architecture combines *Backend as a Service (BaaS)* and *Functions as a Service (FaaS)* to eliminate the need for a continuously running backend server.

==== Traditional Three-Tier Architecture

In a traditional three-tier, client-oriented system, most of the application logic is implemented on the server side.

The client is mostly *unintelligent*, acting primarily as an interface to interact with the application.

Functionalities such as authentication, page navigation, searching and transactions are implemented by the server-side application.

#figure(
  image("../images/5/serverless.png", width: 60%),
  caption: "Serverless architecture",
)

==== Serverless Architecture

In a serverless architecture, the application is composed of a combination of BaaS and FaaS components:

- *Authentication as a Service (BaaS)*: authentication is delegated to an external cloud service.
- *Direct database access (BaaS)*: the client can directly interact with a cloud database (e.g., Firebase), without requiring a traditional backend to mediate every request. Consequently, the client must become more intelligent and handle more application logic.
- *Server-side functionality decomposition*: backend functionalities are split into smaller, independent functions.
- *On-demand execution (FaaS)*: instead of relying on an always-running server, individual functions are triggered by requests or events. Their code is executed when needed and the execution environment can be terminated shortly afterward.

===== Online Advertisement System

Consider an online advertisement system that counts the number of clicks on a specific advertisement.

The system must record every click so that the advertiser can be charged accordingly.

*Traditional approach*

- A dedicated backend data-processing service continuously processes incoming click events.
- The service is long-lived, remaining active even when there are no clicks to process.
- This introduces operational and maintenance costs associated with keeping the service running.

*Serverless approach*

The click-processing functionality can be implemented as a FaaS function:

- Each click triggers the execution of a function.
- The function records the click in a cloud database.
- The function terminates after completing its execution.

This avoids maintaining a continuously running backend service and allows resources to be allocated according to the actual workload.

#figure(
  image("../images/5/serverless2.png", width: 100%),
  caption: "Serverless UI-driven architecture",
)

===== Message-Driven Application

Consider an application that continuously consumes messages from a message broker.

*Traditional approach*

A long-lived message-consumer application continuously listens for incoming messages and processes them. The application must remain running even when no messages are available.

*Serverless approach*

The long-lived message-consumer application is replaced by a FaaS function:

- *Simpler architecture*: there is no need to maintain a continuously running message-consumer service.
- *Event-driven execution*: whenever a message arrives, the corresponding FaaS function is instantiated (when needed) and executed.
- *On-demand resource allocation*: the function processes the message and terminates after completing its task.

This approach is particularly suitable for event-driven workloads because computing resources are used only when messages need to be processed.

#figure(
  image("../images/5/serverless3.png", width: 100%),
  caption: "Serverless message-driven architecture",
)

=== Considerations
In the Serverless version there is no central component.

Application uses both BaaS and FaaS:
- Each component playing a more architecturally aware role: choreography over orchestration
- Main properties:
  - Flexibility
  - Extendibility
  - Division of concerns
  - Cost reduction
  - Increased resilience
  - Better fault tolerance

But higher complexity and, possibly, vendor lock-in

=== Takeaways
#figure(
  image("../images/5/takeway.png", width: 100%),
  caption: "Takeaways",
)

== Characteristics of FaaS (Functions as a Service)

FaaS allows developers to execute backend code without managing their own server systems or long-lived server applications.

There is no need to provision a server, virtual machine or container running a continuously active application. The cloud provider manages the execution infrastructure and allocates resources whenever a function is invoked.

=== No Servers to Provision

With FaaS, developers do not need to provision or manage servers, including their operating systems, roles, permissions and other infrastructure settings.

According to Amazon, AWS Lambda provides the following capabilities:

1. Run code without provisioning or managing servers.
2. Pay only for the compute time consumed, with no compute charges when the code is not running.
3. Run code for virtually any type of application or backend service, without infrastructure administration.
4. Simply upload the code: Lambda takes care of everything required to execute it.
5. Automatically scale the code while maintaining high availability.
6. Configure functions to be triggered automatically by other AWS services.
7. Invoke functions directly from web or mobile applications.

=== No Long-Running Servers and Sub-Second Metering

FaaS is about running backend code without managing server infrastructure or maintaining long-lived server applications.

- No continuously running server, VM or container is required.
- Functions are executed only when invoked.
- Compute resources are released when execution finishes.
- Billing is based on actual execution rather than continuously allocated resources.

With AWS Lambda, the pricing model includes:

- *Execution duration*: compute time is measured in increments of 100 ms (according to the pricing model described in the slides).
- *Number of invocations*: charges also depend on how many times the function is triggered.

Therefore, no compute charges are incurred while the function is not executing.

=== Language Agnostic

FaaS offerings generally do not require developers to write code using a specific framework or library.

FaaS functions are regular applications that can be implemented using different programming languages.

For example, AWS Lambda supports:

- JavaScript
- Python
- Go
- JVM languages (Java, Clojure, Scala, etc.)
- .NET languages

More generally, functions can be implemented in any language supported by the provider's execution environment, including languages that can be compiled into a Unix process or packaged into a Docker container.

=== Resource Provisioning

Deployment in a FaaS environment is very different from traditional systems because there are no continuously running server applications to configure.

The developer simply uploads the function code to the FaaS provider.

The provider automatically handles everything necessary for its execution, including:

- Provisioning the required resources.
- Instantiating virtual machines or execution environments.
- Managing processes.
- Allocating computing resources.

The developer does not need to configure or maintain the underlying infrastructure.

=== Automatic Scalability

Horizontal scaling in FaaS is completely automatic, elastic and managed by the provider.

For example, if an application needs to process 100 requests simultaneously, the provider automatically allocates the resources and executes the required function instances in parallel, without requiring additional configuration from the developer.

The provider handles all underlying resource provisioning and allocation. No cluster or VM management is required from the user's side.

=== Event-Driven Execution

FaaS functions are typically triggered by events defined and supported by the cloud provider.

Examples of events supported by AWS Lambda include:

- *S3 updates*: changes to files or objects stored in Amazon S3.
- *Time-based events*: scheduled tasks executed at specific times or intervals.
- *Messages*: new messages added to a message queue.

When the corresponding event occurs, the provider invokes the associated function.

=== HTTP Requests and API Gateway

Most FaaS providers also allow functions to be invoked in response to HTTP requests through a component called an *API Gateway*.

An API Gateway acts as an HTTP server where routes are defined through configuration. Each route is associated with a resource handler responsible for processing requests to that route.

In a serverless architecture, these handlers are often FaaS functions.

The request-handling process works as follows:
+ A client sends an HTTP request to the API Gateway.
+ The API Gateway examines the request and identifies the matching route from its routing configuration.
+ If the route is associated with a FaaS function, the API Gateway invokes that function.
+ The function executes its logic and returns a result to the API Gateway.
+ The API Gateway transforms the result into an HTTP response and sends it back to the original client.

Beyond request routing, API Gateways may also provide additional functionalities, such as:

- Authentication.
- Input validation.
- HTTP response code mapping.
- Request and response transformation.

Amazon API Gateway is itself a BaaS service: it is configured by the developer but does not need to be provisioned or operated manually.

#figure(
  image("../images/5/gateaway.png", width: 100%),
  caption: "API Gateway",
)


=== Stateless Execution

FaaS functions have significant restrictions concerning *local state*, meaning data stored in memory (variables) or on the local disk of a function instance.

There is no guarantee that local state will persist across multiple function invocations.

For this reason, FaaS functions are generally described as *stateless*.

More precisely, any state that must persist between invocations needs to be externalized outside the function instance, typically using external services such as:

- Cloud databases.
- Object storage.
- Distributed caches.
- Message brokers.

Each invocation should therefore be able to retrieve the required persistent data from an external storage service rather than relying on the local state of a previous execution.

=== Function Duration

FaaS functions are typically subject to execution-time limits.

For example, an AWS Lambda function can execute for at most *15 minutes* before being terminated.

Consequently, long-lived tasks are not well suited to FaaS.

*Possible solution:* a long-running task can be decomposed into a chain of several smaller FaaS functions, each responsible for a specific operation.

In a traditional environment, the same task might be implemented as a single long-duration process, whereas in a serverless environment it can be divided into multiple independent executions.

=== Startup Latency

A FaaS platform needs some time to initialize a function instance before it can process an event. This startup latency can range from a few milliseconds to several seconds.

There are two possible execution scenarios:

- *Warm start*: the platform reuses an existing instance of the function from a previous invocation. Since the execution environment is already initialized, startup latency is generally lower.
- *Cold start*: the platform creates a new function instance, initializes the execution environment and starts the required processes before executing the function. This introduces additional latency.

Cold starts can be problematic for applications that require low response times.

Their duration depends on several factors:

- The programming language used to implement the function.
- The number of libraries and dependencies.
- The amount of code that needs to be initialized.
- The configuration and resources allocated to the function environment.

#figure(
  image("../images/5/faas2.png", width: 100%),
  caption: "FaaS execution scenarios",
)

=== Open-Source Solutions in the FaaS World

Several open-source tools and platforms are available to simplify the development, deployment and execution of serverless applications.

- *Serverless Framework*: simplifies working with AWS Lambda and API Gateway compared with using the native AWS tools. It also provides some cross-vendor abstraction, allowing developers to work with different cloud providers through a common framework.
- *AWS SAM (Serverless Application Model)*: Amazon's own open-source deployment framework for defining and deploying serverless applications.
- *Apache OpenWhisk*: an open-source platform for event-driven serverless computing.
- *OpenFaaS*: an open-source framework for deploying and managing serverless functions.
- *Azure Functions*: Microsoft's serverless computing platform, with much of its platform made open source.

=== Serverless vs PaaS

The main differences between Serverless Computing and Platform as a Service (PaaS) concern the *level of abstraction, scalability and billing model*.

==== Level of Abstraction

- *PaaS*: the cloud provider offers a platform where developers can deploy and run complete applications. The provider manages the underlying hardware and operating system, but developers still have responsibilities concerning the runtime, application configuration and deployment.
- *Serverless*: takes abstraction a step further. Developers focus on writing individual functions or small services, while the provider manages the execution environment, infrastructure, operating systems and resource allocation.

==== Scaling

- *PaaS*: applications can be scaled manually or automatically, but developers are responsible for ensuring that the application can handle the increased workload. Typically, a baseline allocation of resources remains active even when traffic is low.
- *Serverless*: scaling is automatic and dynamic, adapting to workload demands. Functions can scale horizontally and the platform can scale to zero when there are no requests to process. No manual intervention is required to manage the underlying resources.

==== Billing Model

- *PaaS*: billing is generally based on the resources allocated to the application, regardless of whether they are fully utilized. Therefore, costs may still be incurred when the application is running but receiving little or no traffic.
- *Serverless*: billing is based primarily on actual function execution time and the number of invocations. There are no compute charges when functions are idle, potentially resulting in significant savings for applications with variable workloads.

=== Benefits of Serverless Computing

- *Reduced operational costs*: server infrastructure management is outsourced to the cloud provider. At its simplest, serverless can be considered an outsourcing solution.
- *Reduced development costs*: developers can focus on application logic instead of infrastructure management.
- *Reduced database administration*: using a BaaS database eliminates much of the overhead associated with database installation, configuration and maintenance.
- *Reduced packaging and deployment complexity*: developers upload individual functions instead of configuring and deploying complete server applications.
- *Reduced time to market*: ready-to-use backend services and simplified deployment allow applications to be developed and released faster.
- *High flexibility*: functions can be independently developed, deployed and scaled.
- *Reduced execution costs*: FaaS can be cheaper than traditional server-based solutions when traffic is variable. However, if a system has a very steady workload and continuously uses the full capacity of its servers, traditional infrastructure may be more cost-effective.
- *Greener computing*: dynamic resource allocation can reduce inefficiencies and avoid wasting computing resources when there is no workload.

=== Drawbacks of Serverless Computing

- *Vendor control and Vendor Lock-in*: applications become dependent on the cloud provider's services, APIs and infrastructure. This can lead to several problems:
  - System downtime.
  - Unexpected service limitations.
  - Changes in pricing.
  - Loss of functionality.
  - Forced API upgrades.
- *Multitenancy problems*: serverless infrastructure is shared among multiple customers. This can introduce concerns regarding:
  - Security and isolation.
  - Robustness.
  - Performance variability.
- *Function duration limitations*: execution-time restrictions make FaaS unsuitable for some long-running tasks.
- *Startup latency*: cold starts can introduce delays before a function begins execution.
- *Testing, debugging and monitoring*: these activities can be more difficult in serverless environments because applications are distributed across independent functions and managed services. Traditional debugging techniques may be insufficient, and observability can be more limited.