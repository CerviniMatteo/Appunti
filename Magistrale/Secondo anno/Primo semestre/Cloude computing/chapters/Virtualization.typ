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

=== Workload isolation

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
    image("../images/3/WM.png", width: 50%),
    caption: "Workload migration: different approaches to migrating workloads in virtualized environments.",
)

=== Workload consolidation 
Virtualization makes it possible to consolidate several virtual machines onto a single physical system, reducing the total cost of ownership (TCO).

#definition[TCO][An estimate of all the direct and indirect costs involved in acquiring and operating a product
or system over its lifetime]

#figure(
    image("../images/3/WC.png", width: 50%),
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
    image("../images/3/BM.png", width: 40%),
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
    image("../images/3/H.png", width: 40%),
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