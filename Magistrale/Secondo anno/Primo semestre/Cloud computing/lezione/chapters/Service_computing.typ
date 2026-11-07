#import "@preview/scholia:0.1.0": *
= Service Computing

Web services are software components that can be accessed and invoked over a network, typically using standard protocols such as HTTP or SOAP. They are designed to be modular, reusable, and interoperable, allowing different applications and systems to communicate and exchange data seamlessly.

HTTP has evolved through several versions. HTTP/1.1 was historically the most widely used version for web services, while HTTP/2 and HTTP/3 have introduced significant improvements in performance, security, and efficiency.

The Web has also evolved over time through four main stages:

+ *Web 1.0 – The Web*: The first generation of the Web, characterized by static web pages and one-way communication. Users could mainly access and read information, with very limited interaction.

+ *Web 2.0 – The social Web*: Introduced dynamic and interactive websites, allowing users to create, share, and modify content. Social networks, blogs, wikis, and collaborative platforms became widespread. Web services increasingly enabled communication and data exchange between applications through APIs, particularly RESTful services.

+ *Web 3.0 – Semantic and Intelligent Web*: Aims to make web content more understandable to machines through structured data, semantic technologies, and artificial intelligence. It is also associated with the decentralized Web, based on technologies such as blockchain and peer-to-peer networks.

+ *Web 4.0 – Intelligent and Ubiquitous Web*: An emerging vision of a highly connected Web in which humans, machines, devices, and intelligent agents interact seamlessly. Artificial intelligence, the Internet of Things (IoT), and context-aware services enable more autonomous and personalized interactions.

These developments have progressively enhanced the capabilities of web services. For example, REST (Representational State Transfer) has become a popular architectural style for designing web services, emphasizing simplicity, scalability, interoperability, and statelessness.

== Internet of things (IoT)
#definition[Internet of Things (IoT)][
The Internet of Things is a system of physical objects that can be discovered, monitored,
controlled, or interacted with by electronic devices that communicate over various networking
interfaces and eventually can be connected to the wider internet.]

IoT deals with ubiquitous communication and connectivity:
-  Older definitions focus mostly on connectivity and sensory requirements for entities involved in typical
IoT environments
- New definitions focus give more value to the need for ubiquitous and autonomous networks of objects where identification and service integration have an important and inevitable role. 

=== IoT as a service-oriented paradigm

#definition[IoT service(informal definition)][A service is a program that performs specific tasks or provides value to users or other systems, typically over a network.]

#definition[IoT service (formal definition)][A service in the context of IoT is a software component that provides a specific functionality to other software components or users, and is accessible over a network, often through standard protocols.]

Iot as Servitization of the real world:
- The transformation of physical objects and real-world environments into service-based systems by embedding connectivity, sensors, and smart technologies.
- The notion of physical products evolves to provide continuous, data-driven services rather than being static, standalone entities.

#figure(
  image("../images/8/iot.png", width: 70%),
  caption: "IoT ecosystem",
)

Things as a Service: 
-  Things consume/expose services
-  High number of components involved in single applications
-  Dynamic (re)configuration of application

=== Smart cities scenario with IoT devices
In smart cities, infrastructure like traffic lights, streetlights, and waste management systems are equipped with IoT sensors to collect data.

This data allows cities to offer services such
as real-time traffic management, smart
parking, and waste collection optimization,
improving both efficiency and user
experience


#figure(
  image("../images/8/iot2.png", width: 70%),
  caption: "IoT ecosystem",
)

== Services Computing: a change of perspective

Services Computing is a field of computer science that focuses on designing, developing, deploying, and managing services to enable efficient and scalable interactions between software systems:
- A change was felt needed in systems design, deployment and maintenance compared to classical distributed architectures(web based monolithic apps)
- Traditional (distributed) systems are single systems developed top-down by decomposition:
  - Generally, client-server
  - Tight coupling: A single organization maintain/own the system
- Contemporary distributed systems include third-party sub-systems: 
  - e.g., a banking system does not offer only banking products to customers. It offers insurance contracts, event tickets, ...
  - Loose coupling: Each component is maintained independently from the others
  - Each software component should be able to serve different systems in different ways 

== Ecosystem of Services

A system is a set of elements selected by an observer to identify fundamental objects, their relevant attributes, and the relationships among them that collectively produce a phenomenon.

=== Basic Assumptions

- Objects can be tangible or intangible.
- Objects have attributes that describe their properties.
- Relationships exist among objects.
- Relationships also exist among the attributes of different objects.

=== Types of Systems

#table(
  columns: (1.1fr, 2fr, 2fr, 1.3fr),
  align: left,
  stroke: none,
  inset: 5pt,

  table.hline(),
  table.header(
    [*Type*],
    [*Description*],
    [*Key Characteristic*],
    [*Examples*],
  ),
  table.hline(),

  [#text(size: 8pt)[*Natural Systems*]],
  [#text(size: 8pt)[Biological, geological, or climatological phenomena occurring in the natural world.]],
  [#text(size: 8pt)[Constitutionally organic.]],
  [#text(size: 8pt)[Animals, earthquakes, weather.]],

  [#text(size: 8pt)[*Manufactured Systems*]],
  [#text(size: 8pt)[Designed creations or artifacts produced by living beings.]],
  [#text(size: 8pt)[Consist of designed subsystems defined as components, parts, or assemblies.]],
  [#text(size: 8pt)[Automobiles, computers, houses.]],

  [#text(size: 8pt)[*Socio-technological Systems*]],
  [#text(size: 8pt)[Combinations of natural and manufactured systems.]],
  [#text(size: 8pt)[Interaction between sociological and mechanical aspects.]],
  [#text(size: 8pt)[Businesses, governments, services, cloud computing.]],

  table.hline(),
)

== Software Ecosystems

A Software Ecosystem consists of a set of software solutions that enable, support, and automate the activities and transactions performed by actors within an associated social or business ecosystem, together with the organizations that provide these solutions (Bosch, 2009).

=== Characteristics

- *Heterogeneous actors:* different participants, including developers, users, and organizations.
- *Organic evolution:* the ecosystem evolves naturally rather than being centrally planned.
- *Fluid boundaries:* its boundaries continuously expand as new participants and solutions are introduced.
- *Symbiotic relationships:* participants depend on and benefit from one another.
- *Distributed or market governance:* coordination is distributed among participants rather than controlled by a single entity.
- *Emergent innovation:* innovation often originates from bottom-up contributions.

=== Typical Examples

- App Store ecosystems (iOS/Android).
- npm/JavaScript ecosystem.
- Cloud platforms (AWS, Azure).
- API marketplaces.

=== Core Design Questions

Designing a software ecosystem requires addressing several fundamental questions:

- *Interaction Capabilities:* How can components be designed to interact with one another?
- *Universal Interoperability:* How can we identify components that can interact in any environment?
- *Feature Advertisement:* How can components advertise their features and characteristics?
- *Community Building:* How can we create a community of interacting individuals and components?

=== Service Components Context

In a service-oriented ecosystem, the concept of *individuals* refers to service components implementing specific functionalities.

These components must advertise several types of information:

- *Interaction:* interfaces and expected behavior.
- *Data:* information exchanged between services.
- *Non-functional aspects:* technical specifications, Quality of Service (QoS), business rules, and legal requirements.

=== How to Support Software Ecosystems?

Several technologies and architectural approaches facilitate the development and management of software ecosystems:

- *Protocols (HTTP):* simplify access to services by providing consistent communication interfaces and APIs.
- *Media types and shared data formats (JSON, XML):* simplify data exchange and processing between heterogeneous components.
- *Components (Microservices):* simplify the identification of the functionalities that a service provides and the functionalities it requires.
- *Containers:* simplify service deployment and management while providing isolation and other required properties.

=== What Is Missing Towards Dynamic Systems?

Although these technologies enable interoperability and communication, they are not sufficient to achieve fully dynamic systems.

For example, they do not inherently support automatic service discovery, composition, and execution.

To achieve these capabilities, machines must be able to understand not only how services communicate, but also what they mean and which properties they provide.

This requires:

- *Semantic descriptions:* machine-understandable representations of software functionalities and associated properties.
- *Machine-readable descriptions:* structured information that enables machines to reason about available services.

These descriptions can support:

- *Automatic or semi-automatic service discovery:* finding services that satisfy specific requirements.
- *Service adaptation:* modifying service selection or behavior according to changing conditions.
- *Service composition:* combining multiple services to implement more complex functionalities.
- *Service execution:* enabling the automated invocation and coordination of services.

*Key idea:* Moving towards dynamic service ecosystems requires going beyond syntactic interoperability (common protocols and data formats) towards *semantic interoperability*, allowing machines to understand, discover, combine, and execute services automatically.
== Semantic Annotations
Semantic annotations are machine-readable descriptions that provide additional information about the meaning and properties of services, enabling automatic discovery, adaptation, composition, and execution.
=== Motivation

*Lesson learned:* Semantic Web Services are difficult to manage, mainly because they require specialized skills and significant human effort.

A simpler description format is needed to annotate service properties at the semantic level, enabling machine interpretation and service composition.

One possible approach is to associate *contracts*, defined as *profiles*, with services.

=== Current Initiatives of Interest

- *OpenAPI Initiative (OAI):*
  - A specification based on JSON for describing REST APIs.
  - Used by Swagger UI to visualize and document APIs.
  - Used by Swagger Codegen to generate client code in different programming languages.

- *Dublin Core Application Profile (DCAP):*
  - Provides guidelines for defining metadata records that meet specific application requirements.
  - Ensures semantic interoperability between applications through globally defined vocabularies and models.

=== Resource Profiles (RFC 6906)

A *profile* does not alter the semantics of the resource representation itself. Instead, it allows clients to discover additional semantics associated with that representation, such as:

- Constraints.
- Conventions.
- Extensions.

These semantics complement those already defined by the media type and other mechanisms.

=== Service Profiles and semantic information

Semantic information required to build profiles can be collected from different sources:

- *Informal resource descriptions:* information provided in documents, such as text and tables.
- *Service monitoring and execution:* information collected by observing or executing services.
- *Datasets, domain vocabularies, and ontologies:* structured knowledge that provides domain-specific concepts and relationships.

These sources can be processed using *semantic interpretation methods*, such as:

- Entity linking: identifying and disambiguating entities mentioned in textual descriptions.
- Relation extraction: identifying relationships between entities and concepts.

The extracted information can be represented as *Linked Data* and used to create new descriptions or enrich existing ones.

Profiles can be managed as independent resources:

- Profiles may become *REST resources* that can be created, accessed, updated, and managed like other services.
- The HTTP `OPTIONS` method can be used to associate a profile with a service.

*Key idea:* Semantic annotations provide a lightweight way to enrich service descriptions with machine-interpretable information, making automatic discovery, adaptation, and composition easier without requiring the complexity of full Semantic Web Services.

#figure(
  image("../images/8/profiles.png", width: 80%),
  caption: "Profiles and semantic information",
)

== The rise of edge computing
#definition[Edge computing][Edge computing is a distributed computing paradigm that brings computation and data storage closer to the location where it is needed, to improve response times and save bandwidth.]
*Challenges:*
+ Increasing capabilities/ capacities of Edge resources
+ Data transfer to/ from well-provisioned core data centers is expensive
+ Security/privacy concerns in moving data
+ Not all edge data is essential

*Objectives:*
- Understand when and what data can be analyzed close to where it is captured (i.e., at the edges) – Service/function orchestration
- What is an Edge node?
- How does it connect to IoT and Cloud
- infrastructure?
- Effectively leverage resources close to the edge and in the network to support constraint-driven process (cost security, and QoS)

== API Economy

The *API Economy* refers to the monetization, exchange, and reuse of digital assets and capabilities through Application Programming Interfaces (APIs).

It represents an economic system in which organizations expose their data, services, and processes through APIs, allowing internal or external developers, partners, and ecosystems to build new value-added products and services.

=== The Emergence of the API Economy

Freely available APIs and openly accessible data were among the early drivers of this paradigm.

A new *As-a-Service economy* is emerging, where value is provided and consumed through APIs.

Key factors driving this transformation:

- *Cloud, mobile, and social technologies* are fueling the rapid growth of API-centric and Business-as-a-Service economies.
- *Web-native companies* are co-creating value with other organizations through APIs at an accelerated pace, while traditional enterprises are beginning to explore these opportunities.
- *Agile, scalable, and consumable business services* are expected to transform the business services market, similarly to how cloud computing transformed IT service delivery.

=== API Economy: Driving Digital Transformation

The API Economy enables organizations to:
- Expose internal capabilities to external developers and partners.
- Integrate services across different platforms and organizations.
- Create new business models and revenue streams.
- Accelerate innovation through reuse and collaboration.

=== Challenges

- *Security Risks:* APIs expose data and functionalities that can be exploited if they are not properly secured.
- *Complex Management:* Managing, scaling, monitoring, and maintaining APIs becomes increasingly difficult in large ecosystems.
- *Monetization Balance:* Organizations must find the right balance between freely available APIs and paid access tiers to ensure profitability.

=== API and SOA
Service-Oriented Architecture (SOA) is a design paradigm that structures software systems as a collection of loosely coupled services, which can be independently developed, deployed, and maintained.

#figure(
  image("../images/8/api_soa.png", width:100%),
  caption: "API and SOA",
)

== Systems of Systems

A *System of Systems (SoS)* is a collection of independent, self-contained systems that interact to create a larger, more complex system capable of achieving objectives or functionalities beyond the capabilities of its individual constituent systems.

=== Key Characteristics

- *Operational and managerial independence:* each constituent system operates independently and has its own management.
- *Distributed control:* no single authority governs all subsystems.
- *Emergent behavior:* new capabilities and behaviors arise from the interactions among constituent systems.
- *Complex environments:* commonly found in cyber-physical and critical domains, such as defense, transportation, and smart cities.

=== System of Systems Architecture

#figure(
  image("../images/8/SA.png", width:40%),
  caption: "System of Systems architecture",
)

=== Goal

The goal of a System of Systems is to achieve *emergent capabilities* through the collaboration of autonomous systems, providing functionalities that individual systems cannot achieve independently.

=== System Architecture: How Can a Global System Be Organized?

Enterprise IT systems can be organized into complementary layers, each responsible for different aspects of the organization's activities.

This architecture moves away from the traditional, centralized, on-premises model, where IT infrastructure is under full organizational control, towards a *distributed computing model*.

Different types of applications can reside in different environments, depending on:
- Client expectations.
- Risk and security requirements.
- Regulatory and compliance constraints.
- Service continuity requirements.

=== Enterprise IT Systems: Complementary Layers

Enterprise IT systems tend to be composed of complementary systems:

- *Systems of Record:* manage business data and transactions.
- *Systems of Engagement:* facilitate interactions and collaboration between people.
- *Systems of Insight:* analyze data to generate actionable intelligence.
- *Systems of Automation:* automate tasks and connect digital systems with the physical world.

=== Systems of Engagement

Systems of Engagement (SoE) are designed to facilitate interaction, collaboration, and communication between people, focusing on personalized and user-centric experiences.

Key characteristics:

- Represent the external and visible part of an enterprise system.
- Focus on people and products rather than internal business processes.
- Lightweight and dynamic.
- Provide interfaces through which customers, employees, and partners interact with the organization.

=== Systems of Record

Systems of Record (SoR) are traditional enterprise systems and applications responsible for managing business transactions and maintaining the records that constitute the organization's information.

Key characteristics:

- Represent the internal and generally invisible part of an enterprise system.
- Focus on business processes and structured data, such as transactions, accounting, and inventory.
- Heavyweight and relatively static.
- Databases are at the center of these systems.
- The network is primarily considered a transport mechanism.
- Essential for day-to-day business operations.
- Must satisfy regulatory and compliance requirements.
- Require high Quality of Service (QoS), particularly in terms of performance and availability.
- OLTP (Online Transaction Processing) and Business Intelligence are important drivers.

=== Systems of Insight

A *System of Insight (SoI)* analyzes data and generates actionable intelligence to guide decision-making processes.

It collects, processes, and interprets data from different sources to produce insights that organizations can use to improve:

- Business operations.
- Customer experiences.
- Strategic outcomes.

Systems of Insight bridge the gap between *data and action* and power the digital business of the future.

*Loop of activities:*

1. *Discover:* identify the insights that matter most.
2. *Embed:* integrate these insights into the software used by customers and employees to interact with the organization.
3. *Measure and learn:* continuously evaluate the results and use feedback to improve future decisions.

#figure(
  image("../images/8/SoI.png", width:70%),
  caption: "Systems of Insight",
)

=== Systems of Automation

Systems of Automation(SoA) are designed to automate tasks and processes, reducing or eliminating the need for human intervention.

Key characteristics:

- Focus on connecting and automating the physical world.
- Coordinate actions between different systems and devices.
- Enable automated execution of tasks and processes.

=== Systems of Engagement: Applications and Goals

According to Geoffrey Moore (2010), a System of Engagement describes how IT should interact with people, providing context-rich, immediate, and intuitive digital experiences.

Its purpose is to empower customers, employees, and partners through applications and smart products that help them make decisions and act immediately when needed.

Systems of Engagement represent a shift from traditional enterprise applications, which primarily focus on recording transactions, towards systems that focus on people, interactions, and real-time experiences.

This transformation is supported by the convergence of:

- Mobile technologies.
- Social platforms.
- Cloud computing.
- Big Data.

*Goals of Systems of Engagement:*

- *Improve customer interactions:* satisfy increasingly demanding customer expectations.
- *Enable self-service:* allow customers to independently access services and perform operations, increasing satisfaction.
- *Attract new business:* create new opportunities through innovative business models and digital experiences.

=== System of Systems: IBM Framework

In the IBM framework, the enterprise is organized into four complementary layers:

- Systems of Record.
- Systems of Engagement.
- Systems of Insight.
- Systems of Automation.

Each layer is a system in its own right:

- They operate independently.
- They may have different governance models, technologies, and lifecycles.
- They provide specialized functionalities.

The enterprise as a whole functions as a *System of Systems*, where coordination and interaction among these independent layers produce emergent capabilities that go beyond what each system can achieve individually.

*Key idea:* Systems of Record manage data and transactions, Systems of Engagement support human interaction, Systems of Insight transform data into intelligence, and Systems of Automation execute tasks. Their collaboration enables a more intelligent, integrated, and automated enterprise.

=== Smart healthcare platform - An example of System of Systems
A smart healthcare platform has:
- System of Record: electronic health records(EHR).
- System of Engagement: patient apps and clinician dashboards.
- System of Insight: analytics predicting patient risk.
- System of Automation: workflows triggering interventions and notifications.

#figure(
  image("../images/8/HC.png", width:45%),
  caption: "Smart healthcare platform - An example of System of Systems",
)

== Service Science

#definition[Service science][According to Paul Horn, head of IBM Research, *Service Science* is the interdisciplinary application of science, engineering, and management with the purpose of improving services.]

Service Science contributes to systematic innovation and increased productivity. It provides a scientific approach to improving services through greater predictability and improvements in:

- Productivity and quality.
- Performance and compliance.
- Service development and knowledge reusability.
- Operational innovation.

According to the *Innovate America* report, this discipline aims to address fundamental innovation challenges of the 21st century, including:

- How to restructure organizations.
- How to manage technological innovation.
- How to simulate systems with complex behaviors.

=== Service Systems

A *Service System* integrates people, organizations, technologies, and information resources to co-create value.

Service systems combine these resources in different proportions to deliver value and provide competencies as services.

Their ability to scale depends on how effectively these resources are combined and coordinated.

According to Spohrer et al. (2007), a service system is a configuration of resources that enables value co-creation through the interaction of people, organizations, technology, and information.

#figure(
  image("../images/8/SS.png", width:40%),
  caption: "Service Systems",
)

=== What Is Service Science?

The fundamental idea is that every phenomenon can be studied scientifically. As stated by Newell, Perlis, and Simon (1967):

"Wherever there are phenomena, there can be a science to describe and explain those phenomena."

*Service Science studies service phenomena and service systems*.

==== Why Is Service Science Difficult?

Service Science is inherently multidisciplinary because services depend on the interaction of several elements:

- *People:* individuals collaborate with one another and interact with technology and organizations to provide value to customers.
- *Technology:* supports service delivery, coordination, and interaction.
- *Organizations:* provide the structures and processes necessary to deliver services.
- *Value co-creation:* providers and customers collaborate to generate value.
- *Shared information:* coordinates activities through common languages, laws, measurements, and models.

Therefore, a service system is a complex *socio-techno-economic system*.

==== Service Systems as Complex Systems

A service system can be understood as a value co-production configuration involving:

- People and technology.
- Internal and external service systems.
- Value propositions connecting the different participants.
- Shared information supporting coordination.

Service systems are both:

- *Artificial:* they are deliberately designed and organized.
- *Natural:* they evolve and are shaped by evolutionary forces and interactions among their participants.

Their growth requires innovation that combines people, technology, organizations, value, shared information, and customers.

=== Goals of Service Science

Service Science aims to establish a scientific approach to understanding and improving services.

Its main objectives are:

- *Understand service systems:* study their design, evolution, and emergent properties.
- *Improve productivity:* understand how innovation can generate productivity gains in the service sector.
- *Scientific modeling:* apply scientific methods and systematic modeling to services, similarly to what enabled significant improvements in the manufacturing industry.
- *Predictability:* help providers and customers forecast the future effects and risks of introducing new services.
- *Risk sharing:* enable providers and customers to rationally share the effects and risks associated with service introduction.

=== The T-Shaped Service Science Professional

A *Service Science professional* works in interdisciplinary teams, collaborating with scientists, engineers, managers, and designers.

To work effectively, they must combine broad communication and collaboration skills with deep expertise in a specific domain.

The concept of a *T-shaped professional* describes this combination of two complementary dimensions:

#figure(
  image("../images/8/T.png", width:50%),
  caption: "T-shaped professional",
)


==== Depth (Vertical Dimension)

Represents specialized expertise in a specific domain, including:

- Problem-solving skills.
- Knowledge of tools and methodologies.
- Practical experience.

==== Breadth (Horizontal Dimension)

Represents the ability to collaborate and communicate across different disciplines, including:

- Communication and collaboration skills.
- Knowledge of different domains and their terminology.
- Experience working in interdisciplinary environments.

==== Required Competencies

A Service Science professional should be able to:

- *Evaluate IT alternatives:* ensure that new service implementations or adaptations consider technological alternatives, cultural factors, and human-system dynamics.
- *Analyze complex systems:* model and understand large and complex service systems across different sectors of the service economy.
- *Interact with customers:* demonstrate skills comparable to those of a business consultant, helping organizations improve productivity, quality, regulatory compliance, and innovation.
- *Continuously learn:* discover, analyze, and implement emerging service innovation frameworks, methodologies, and tools.

*Key idea:* A T-shaped professional combines deep technical or domain-specific expertise with broad interdisciplinary communication skills. This combination enables effective collaboration and innovation in complex service systems.