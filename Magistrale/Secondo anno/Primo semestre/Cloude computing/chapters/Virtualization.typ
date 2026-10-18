#import "@preview/scholia:0.1.0": *
= Virtualization

Virtualization allows multiple virtual environments to share the same physical hardware. It improves resource utilization, isolation and flexibility, and is a key technology in cloud computing.

Computers consist of input, output, storage, datapath and control components. The CPU executes instructions loaded into RAM, while the OS manages hardware and processes, enabling multitasking through CPU time-sharing.

the OS provides an abstraction layer between applications and hardware, allowing programs to run without direct hardware access. This is achieved through:
- *Unprivileged instructions:* available to programs.
- *Privileged instructions:* reserved for the OS.
- *System calls:* allow applications to request OS services.
- *APIs:* provide high-level programming interfaces.

== Emulation

#definition[Emulation][Emulation is a technique where one computer system (the host) mimics the hardware and instruction set of a different computer system (the guest).]

An emulator translates instructions from the guest architecture into instructions the host can execute,
recreating the complete behavior of the original system in software.

#figure(
    image("../images/3/emulation.png", width: 60%),
    caption: "Emulation: the host system mimics the guest system's hardware and instruction set.",
)

== Virtualization and Virtual Machines

#definition[Virtualization][Virtualization is a technology that creates abstracted, logical instances of physical computing resources.]

Virtualization uses a *hypervisor* (or Virtual Machine Monitor) to partition physical hardware and create multiple isolated virtual environments called
Virtual Machines (VMs). 

Each VM runs its own operating system and applications, believing it has dedicated
hardware, while sharing the underlying physical resources.


#table(
  columns: (auto, auto, auto),
  align: (left, left, left),
  stroke: none,
  
  // Linea superiore spessa (Top rule)
  table.hline(stroke: 1.5pt),
  
  // Intestazione
  [Aspect], text(fill: rgb("#0070C0"))[Virtualization], text(fill: rgb("#0070C0"))[Emulation],
  
  // Linea centrale sottile (Mid rule)
  table.hline(stroke: 0.5pt),
  
  // Riga 1
  text(fill: rgb("#0070C0"), weight: "bold")[Architecture],
  [Same ISA (e.g., x86 on x86)],
  [Different ISA (e.g., ARM on x86)],

  // Riga 2
  text(fill: rgb("#0070C0"), weight: "bold")[Performance],
  [Near-native speed],
  [Significantly slower],

  // Riga 3
  text(fill: rgb("#0070C0"), weight: "bold")[Translation],
  [Minimal/no instruction translation],
  [Full instruction translation required],

  // Riga 4
  text(fill: rgb("#0070C0"), weight: "bold")[Use case],
  [Server consolidation, cloud computing],
  [Legacy system preservation, cross-platform testing],

  // Riga 5
  text(fill: rgb("#0070C0"), weight: "bold")[Example],
  [VMware ESXi, KVM, Hyper-V],
  [QEMU (in full emulation mode), \ DOSBox, game console emulators],
  
  // Linea inferiore spessa (Bottom rule)
  table.hline(stroke: 1.5pt)
)

Virtual machine: provides a complete virtualized hardware platform to support
running a complete operating system.

The resources of the underlying physical machine can be shared among several
virtual machines, each with its own operating system.

Created and managed by a Hypervisor (a.k.a. Virtual Machine Monitor).
Examples: 
- VirtualBox
- KVM
- VMware
- Xen

#definition[Process Virtual Machine][A Process Virtual Machine (also called application virtual machine or managed runtime environment) is a virtualization layer that provides a platform-independent execution environment for a single 
process or application.]

Unlike system virtual machines that virtualize entire hardware systems, process VMs virtualize only the resources needed to execute a specific application:
- *Process-level abstraction*: Virtualizes at the application layer, not the hardware layer
- *Single application*: Each VM instance runs one application or process
- *Platform independence*: "Write once, run anywhere" - code runs on any platform with the VM
- *Managed execution*: Provides runtime services like memory management, garbage collection, and security
*Intermediate representation*: Applications are typically compiled to platform-independent bytecode, which the VM interprets or JIT-compiles
#figure(
    image("../images/3/JVM.png", width: 25%)
)
#note[In this course we will consider only System Virtual Machines]

== Hypervisor
#definition[Hypervisor][A hypervisor (or Virtual Machine Monitor) is a software layer that enables virtualization by managing and allocating physical resources to multiple virtual machines (VMs) running on a single physical host, by
abstracting and partitioning physical hardware resources.]

#figure(
    image("../images/3/VM.png", width: 80%),
    caption: "Computer architecture with a hypervisor managing multiple virtual machines (VMs) on a single physical host.",
)

It leverages hardware virtualization features (such as Intel VT-x or AMD-V) provided by modern CPUs to efficiently manage virtual machines.

Shares the available resources in such a way that each VM sees them as dedicated.


=== CPU Virtualization and Protection Rings
Modern CPUs define protection levels (rings) from Ring 0 (highest privilege) to Ring 3 (lowest privilege).

Operating Systems kernels expect to run at Ring 0 to execute privileged instructions directly on hardware.

#figure(
    image("../images/3/rings.png", width: 50%),
    caption: "Protection rings",
)

#note[Hypervisors need to intercept these instructions: early solutions used binary translation and trap-and-emulate.]

In a virtualized environment, the guest OS believes it has full control over the hardware, but it actually runs in a deprivileged mode (typically user mode or a less privileged ring).

When the guest OS attempts to execute a privileged instruction, the CPU generates a trap(exception), transferring control to the hypervisor, which then emulates the
instruction's behavior in a safe, virtualized manner.

Binary translation is a virtualization technique that dynamically scans, analyzes, and rewrites guest code at runtime to replace problematic instructions with safe equivalents that can be executed in a virtualized environment.

#note[It was the solution VMware developed to virtualize x86 architecture before hardware virtualization support existed.]

Hardware-assisted virtualization (Intel VT-x, AMD-V) introduced new CPU modes that allow guest OSes to run as if they were in Ring 0, while still being controlled by the hypervisor.

CPUs add a new mode that lets the hypervisor run in “root mode” while the guest OS runs in “non-root mode.”

When the guest tries to execute a privileged instruction, the CPU automatically traps it and hands control to the hypervisor (Privileged instruction handling).

But also:
- Efficient context switching: between guest and host environments.
- Memory virtualization support
- I/O virtualization: technologies like Intel VT-d and AMD IOMMU allow safe and efficient device sharing between VMs.

=== Memory Virtualization
Memory management is a critical challenge in virtualization: guest OS maintains its own page tables assuming it owns physical memory:
- *Shadow Page Tables*: hypervisor maintains synchronized copies of guest page tables, translating guest-virtual to host-physical addresses (but with high overhead).
- *Hardware-Assisted Page Tables*: Extended Page Tables(EPT, Intel) or Nested Page Tables (NPT, AMD) add a second level of hardware translation, reducing overhead.

These technologies drastically improved performance, enabling scalable  virtualization in cloud data centers.

#figure(
    image("../images/3/VM2.png", width: 40%),
    caption: "Memory virtualization: guest OS maintains its own page tables, while the hypervisor translates guest-virtual to host-physical addresses.",
)

=== I/O Virtualization

Input/Output devices must also be virtualized for guest systems:
- *Device emulation*: hypervisor emulates hardware devices, highly
  portable but slow.
- *Paravirtualized drivers* (e.g., VirtIO): guest OS communicates
  directly with hypervisor through optimized interfaces, achieving
  better performance.
- *Direct device assignment* with SR-IOV (Single Root I/O Virtualization): near-native performance by partitioning PCI devices, at the cost of flexibility and migration limitations.

#figure(
    image("../images/3/IO.png", width: 40%),
    caption: "I/O virtualization: different approaches to virtualizing input/output devices for guest systems.",
)

=== Network Virtualization

Network virtualization abstracts physical networking resources (switches, routers, links) into *software defined logical networks* (SDN).

It allows multiple isolated virtual networks to coexist on the same physical infrastructure, enabling multi-tenancy in cloud data centers.

Virtual switches (Linux bridge, Open vSwitch) connect VMs or containers within each host as if they were plugged into a real switch.

Overlay networks (e.g., VXLAN, GRE tunnels) interconnect these virtual switches across hosts, creating logical topologies independent of the underlying physical network.

Benefits include: 
- Strong isolation
- Programmability through SDN controllers, 
- Elastic provisioning, 
- Simplified management of large-scale infrastructures

== Virtualization Benefits
Virtualization provides:
- A unified view of physical resources, allowing resources to be on different physical machines or on the network
- Centralized management of hardware and software
- Workload isolation: programs are executed inside the VM and are isolated with respect to the host or other VMs, it provides security
- Consolidation of virtualized items
- Optimization of physical resource usage
- Easy migration of virtualized items
- Easy way to implement Redundancy.
- Virtualized Items can be easily copied

=== Workload Isolation

Through virtualization, workload isolation is achieved since all program instructions are fully confined inside a VM, which leads to improvements in security.

Reliability is achieved because software failures inside one VM do not affect others.
The isolation ensures that a failure in one virtual environment does not propagate to others, enhancing the overall reliability of the system.

Performance control is attained since execution of one VM should not affect the performance of another VM.

#figure(
    image("../images/3/WI.png", width: 50%),
    caption: "Workload isolation: different approaches to isolating workloads in virtualized environments.",
)
=== Workload Migration
Workload migration, a.k.a. application mobility,improves:
- Hardware maintenance
- Performance
- Fault tolerance.
It is done by allowing the guest OS within a VM to be suspended, migrated to a different platform, and resumed immediately or preserved to be restored at a later date.

A VM’s state includes a full disk, configuration files, and an image of its memory (RAM). 

#figure(
    image("../images/3/WM.png", width: 45%),
    caption: "Workload migration: different approaches to migrating workloads in virtualized environments.",
)

=== Workload Consolidation 
Virtualization makes it possible to consolidate several virtual machines onto a single physical system, reducing the total cost of ownership (TCO).

#definition[TCO][An estimate of all the direct and indirect costs involved in acquiring and operating a product
or system over its lifetime]

#figure(
    image("../images/3/WC.png", width: 45%),
    caption: "Workload consolidation: different approaches to consolidating workloads in virtualized environments.",
)

== Taxonomy of Hypervisors
Exist two main types of hypervisors:
- *Type 1 (bare-metal)*: runs directly on the host's hardware, providing better performance and efficiency. Examples: VMware ESXi, Microsoft Hyper-V, Xen.
- *Type 2 (hosted)*: runs on top of a conventional operating system, providing ease of use and compatibility. Examples: VMware Workstation, Oracle VirtualBox, Parallels Desktop.

=== Bare-metal Hypervisors
In this architecture, the hypervisor or VMM is installed on the bare hardware.

The hypervisor communicates directly with system hardware rather than relying on a host operating system.


#figure(
    image("../images/3/BM.png", width: 45%),
    caption: "Bare-metal hypervisors: different approaches to implementing bare-metal virtualization.",
)

The hypervisor is basically a lightweight OS.
#table(
    columns: 2,
    stroke: (x, y) => (top: 0.5pt, bottom: 0.5pt, left: none, right: none),
    [*Category*], [*Details*],
    [Advantages], [Improved I/O performance],
    [Disadvantages], [Difficult to install and configure; depends on the hardware platform],
)


=== Hosted Hypervisors

The host operating system is first installed.

The hypervisor is installed on top of the host OS.

It allows users to run various guest operating systems side by side to their own applications.

#figure(
    image("../images/3/H.png", width: 50%),
    caption: "Hosted hypervisors: different approaches to implementing hosted virtualization.",
)

#table(
    columns: 2,
    stroke: (x, y) => (top: 0.5pt, bottom: 0.5pt, left: none, right: none),
    [*Category*], [*Details*],
    [Advantages], [Ease of installation and configuration; unmodified host OS and guest OS; runs on a wide variety of computers],
    [Disadvantages], [Performance degradation],
)

== Virtualization techniques

Different types of virtualization techniques are available, each with its own advantages and trade-offs, and consints in software and hardware assisteted ones:
- Software-based virtualization:
    - Full virtualization using by binary translation and trap-and-emulate techniques
    - Para-virtualization, where the guest OS is modified to be aware of the hypervisor and communicate with it directly, reducing overhead.
    - OS-level virtualization (containers), where the OS kernel is shared among multiple isolated user-space instances, providing lightweight and efficient virtualization.
- Hardware-assisted virtualization:
    - The hardware implements specific technologies (Intel VT-x, AMD-V) to support virtualization, allowing the hypervisor to run guest OSes in a more efficient manner with less overhead.
    - Full virtualization and para-virtualization can exploit hardware-assisted features to improve performance and reduce complexity.

=== Full Virtualization
#definition[Full virtualization][It is a virtualization technique used to provide a virtual machine environment that is a full emulation of the underlying hardware.]

#figure(
    image("../images/3/FVM.png", width: 60%),
    caption: "Full virtualization: the hypervisor provides a complete emulation of the underlying hardware, allowing unmodified guest OSes to run.",
)

The guest OS:
    - Does not need to be modified, as the hypervisor handles all the complexity of managing the virtual environment
    - Is not aware of the existence of the virtual environment

Each VM is independent of each other.

The hypervisor:
- Executes Privileged instruction by dynamically translating the
instruction of guest OS into a sequence of instruction appropriate to execute in real hardware (Binary Translation).
- Unprivileged instructions are executed directly.

=== Para-virtualization
#definition[Para-virtualization][Para-virtualization is a virtualization technique where the guest OS is modified to be aware that it is running in a virtualized environment.]

Instead of trying to fully emulate hardware (as in full virtualization), the guest OS uses special calls to interact directly with the hypervisor: these calls are
usually called *hypercalls*.

#figure(
    image("../images/3/PVM.png", width: 35%),
    caption: "Para-virtualization: the guest OS is modified to be aware of the virtualized environment, and uses special calls to interact with the hypervisor.",
)

This approach is a little different than the full virtualization technique, the guest os are aware of the virtualized environment and use special calls to interact with the hypervisor.

This translates in:
- Performance boost
- Seamless integration (mouse, keyboard, screen)
- Reduced security

#note[Para-virtualized drivers are optimized, which are virtualization-aware device drivers that replace slow device emulation with direct and efficient communication between the guest OS and the hypervisor.

Example: VirtIO (KVM/QEMU): standard for para-virtual I/O devices (network, block storage, etc.).]

=== OS-level virtualization - Containerization

#definition[OS-level virtualization][OS-level virtualization is a virtualization technique in which the host operating system itself provides multiple isolated
execution environments, known as containers (or zones, jails, etc.), rather than emulating full hardware machines.]

#figure(
    image("../images/3/CVM.png", width: 30%),
    caption: "Containerization: the host OS provides isolated execution environments, known as containers.",
)

Unlike hypervisor-based virtualization, OS-level virtualization shares the same kernel between all containers.

Each container runs as a set of isolated processes, with its own view of the filesystem, process table, network stack, and resource quotas.

The virtualization capability is provided by the host OS, which performs all the functions of a fully virtualized hypervisor:
- Linux Containers (LXC): lightweight virtualization for Linux, providing isolated environments with minimal overhead.
- Docker: a popular platform for developing, shipping, and running applications in containers, built on top of LXC and providing additional features like image management and orchestration.
- Podman: a daemon-less container engine for developing, managing, and running OCI containers on Linux systems.
- LXD: a lightweight container hypervisor for Linux, providing a secure and efficient environment for running containers.
- Kubernetes: an open-source container orchestration platform for automating deployment, scaling, and management of containerized applications, which accepts some times of pods, such as docker containers and Podman containers.

== Service Models

Server models define how server resources and services are provided to users. They differ in how physical hardware, operating systems, applications, and resources are managed and shared. 

Virtualization allows multiple isolated environments to run on the same physical server, improving resource utilization, flexibility, and scalability
=== Server Virtualization

Server virtualization divides a physical server into multiple isolated virtual machines (VMs) through a hypervisor. Each VM runs its own operating system and applications.

==== Domain Controller (DC)

On Microsoft Windows Servers, a Domain Controller (DC) handles security authentication requests within a Windows domain.

#figure(
    image("../images/3/DC.png", width: 45%),
    caption: "Comparison of different server virtualization approaches.",
)

==== Physical Server Issues

Physical servers present challenges related to backup and restore, OS rebuilding, data recovery, and disaster recovery. They may also create dependence on the same vendor, model, and hardware configuration.

#figure(
    image("../images/3/issue.png", width: 20%),
    caption: "Issue meme.",
)

==== Virtual Private Server (VPS)

A Virtual Private Server (VPS) is a virtual machine running on a shared physical server while behaving like a dedicated server. 

It is created through virtualization using a hypervisor, shares CPU, memory, storage, and network resources with other VPSs, and runs its own OS and applications. 

It provides root or administrator access and ensures logical isolation from other virtual servers.

#figure(
    image("../images/3/VPS.png", width: 35%),
    caption: "Virtual Private Server (VPS) architecture.",
)

==== Server Virtualization Benefits

Server virtualization enables consolidation, allowing multiple virtual servers to share physical hardware and improve resource utilization across CPUs, memory, network interface cards (NICs), and disks. 

Centralized management simplifies administration and maintenance, while migration allows VMs to move between compatible hosts. High availability and fault tolerance help maintain service continuity and reduce the impact of hardware failures when supported. Backup, restoration, and disaster recovery become easier, and resources can be adjusted to meet changing needs. 

Hardware independence enables the use of servers from different vendors, types, and models. Reduced hardware requirements, physical space, and maintenance costs lower the total cost of ownership (TCO), while improved resource utilization increases efficiency.

Host servers can be connected through a Storage Area Network (SAN), which provides shared storage and facilitates migration and recovery.

#figure(
    image("../images/3/SVM.png", width: 65%),
    caption: "Server Virtualization Model (SVM) example.",
)

=== Desktop Virtualization

Desktop virtualization separates a user's desktop environment, including the OS, applications, data, and settings, from the physical device used to access it. 

The desktop runs inside a VM on a centralized server, typically in a data center or cloud, and is accessed remotely through a client application or thin client.

#figure(
    image("../images/3/DVM.png", width: 80%),
    caption: "Desktop Virtualization Model (DVM) example.",
)

==== Virtual Desktop Infrastructure (VDI)

Virtual Desktop Infrastructure (VDI) is the hardware and software infrastructure that runs user desktops inside VMs hosted on centralized servers. 

It enables centralized desktop and data management while maintaining personalized environments for each user. 

#figure(
    image("../images/3/VDI.png", width: 60%),
    caption: "Virtual Desktop Infrastructure (VDI) example.",
)

Remote access from different devices and locations improves mobility, while centralized security policies enhance protection and reduce administration and maintenance costs.

==== Desktop Virtualization Benefits

Desktop virtualization allows multiple operating systems to run on the same hypervisor host, improving hardware utilization through shared resources.

Centralized service pack installation, OS patching, and upgrades simplify maintenance. High availability and fault tolerance improve service continuity, while support for multimedia and memory-intensive applications depends on the available infrastructure. 

Desktops can be accessed through LAN, WAN, the Internet, and mobile devices. 

Solutions supporting local VM execution, such as VMware Player or XenClient, can also provide offline access: an example is Microsoft VDI.

=== Application Virtualization

Application virtualization delivers applications from centrally managed servers as a service, avoiding traditional installation and management on every user device. 

Users launch applications through familiar access points and interact with them as if they were installed locally.

==== Application Delivery Methods

Application streaming delivers the application to the desktop, where it runs locally. 

In contrast, terminal services execute the application on the server and transmit display information, user input, and session data between the server and client.

#figure(
    image("../images/3/AVM.png", width: 100%),
    caption: "Application Virtualization example.",
)

==== Application Virtualization Benefits

Application virtualization centralizes application management, upgrades, and deployment, enabling rapid delivery and on-demand access while improving the utilization of shared server resources. 

It can reduce licensing and maintenance costs and provide role-based access control through policies, including role-specific application functionality. 
Application isolation helps reduce software conflicts, while support for multiple versions of the same application depends on the virtualization solution. 
Multimedia and memory-intensive applications can be supported depending on server capacity. 

Applications can also be accessed remotely through LAN, WAN, the Internet, and mobile devices.