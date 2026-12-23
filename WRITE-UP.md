# SOUTHQUINN.Local Write-UP

SouthQuinn.local is an Active Directory domain designed to provide centralized authentication and management across the company's three branches: South Africa, Nigeria and Kenya. I organized the domain by location, with each branch containing five Organizational Units (OUs): IT, Accounting, Human Resources, Sales and Management. I left the number of users, computers and servers flexible so the environment can grow with each branch.

**Environment**

- Domain Controller OS: Windows Server 2022
- Forest/Domain Functional Level: Windows Server 2016

**Purpose**

I built this lab to demonstrate centralized authentication, Group Policy Objects (GPOs) and role-based access control. I also used the environment to explore additional Windows Server and Active Directory features as the lab developed.

**OU Structure**

```
SouthQuinn.local
├── South Africa
│   ├── IT
│   ├── Accounting
│   ├── Human Resources
│   ├── Sales
│   └── Management
├── Nigeria (same 5 OUs)
└── Kenya (same 5 OUs)
```

![Screenshot 1](Screenshots/Phase-1/001.png)

![Screenshot 2](Screenshots/Phase-1/002.png)

### Group Policy Management

#### Configuring Group Policy settings

1. **Password Policy**

I used Group Policy Management (GPMC) to configure password requirements for the **SouthQuinn.local** domain. In the Group Policy Management Editor, I navigated to:

**Computer Configuration > Policies > Windows Settings > Security Settings > Account Policies > Password Policy**

I configured the following password policy settings:

- **Minimum Password Length**

I set the minimum password length to **12 characters**, requiring users to choose passwords of at least that length.

![Screenshot 3](Screenshots/Phase-1/003.png)

- **Password Must Meet Complexity Requirements**

I opened the properties of **Password Must Meet Complexity Requirements** and reviewed the Explain tab to understand how Windows evaluates password complexity, including its use of different character categories.

![Screenshot 4](Screenshots/Phase-1/004.png)

- **Minimum Password Age**

I set the minimum password age to **30 days** and the maximum password age to **90 days**. The minimum age prevents users from repeatedly changing their passwords in a short period to work around password history requirements, while the maximum age requires a password change after the configured period.

1. Drive Mapping GPO 

After configuring the password policy, I created a Drive Mapping GPO in Group Policy Management Editor. The aim was to give users access to a shared network location through a consistent drive letter when they sign in.

I navigated to the following location:

**User Configuration > Preferences > Windows Settings > Drive Maps**

I opened Drive Maps and created a new mapped-drive preference. Using Group Policy Preferences lets me manage drive mappings centrally instead of configuring the same network location manually on each computer.

![Screenshot 5](Screenshots/Phase-1/005.png)

![Screenshot 6](Screenshots/Phase-1/006.png)

1. Desktop Wallpaper Policy

I then created a GPO to control the desktop wallpaper and prevent users from changing the assigned background. I downloaded the image I wanted to use before configuring the policy.

After downloading the wallpaper, I opened Group Policy Management Editor and navigated to:

**User Configuration > Policies > Administrative Templates > Desktop > Desktop**

I opened the **Desktop Wallpaper** policy and changed its status to **Enabled**.

I then entered the wallpaper location:

**C:\Users\Administrator\Pictures**

I left the Wallpaper Style set to **Fill**.

I also checked the downloaded wallpaper file in File Explorer to confirm its location in the Pictures folder.

This gave me a way to manage desktop appearance centrally through Group Policy.

![Screenshot 7](Screenshots/Phase-1/007.png)

![Screenshot 8](Screenshots/Phase-1/008.png)

1. Restricting Users from accessing the control panel 

I then configured another GPO called **Restrict Control Panel Access**.

I opened Group Policy Management Editor and navigated to:

**User Configuration > Policies > Administrative Templates > Control Panel**

I located the setting called **Prohibit access to Control Panel and PC settings** and opened its properties.

I changed the policy setting from Not Configured to **Enabled**.

I enabled this setting to prevent users from opening Control Panel and PC Settings. I used the policy settings list to check that the setting was enabled. This allows me to manage access to system settings centrally rather than configuring each computer individually.

![Screenshot 9](Screenshots/Phase-1/009.png)

![Screenshot 10](Screenshots/Phase-1/010.png)

1. Restricting USB Devices 

I then configured a GPO called **Disable USB Devices** to restrict access to removable storage through centralized Group Policy management.

I opened the Group Policy Management Editor and navigated to the Removable Storage Access policy settings.

I located the setting called **All Removable Storage classes: Deny all access** and opened its properties.

I changed the policy setting to **Enabled**.

Enabling this setting prevents users within the policy's scope from accessing removable storage devices, including USB drives.

![Screenshot 11](Screenshots/Phase-1/011.png)

1. Account Lockout Policy 

I opened the Account Lockout Policy in Group Policy Management Editor and enabled **Account lockout threshold**, setting it to **4 invalid logon attempts**. I also set the lockout duration to 30 minutes and the counter reset period to 30 minutes. These settings make repeated password guessing more difficult by temporarily locking an account after four unsuccessful attempts.

![Screenshot 12](Screenshots/Phase-1/012.png)

![Screenshot 13](Screenshots/Phase-1/013.png)

I then created a second virtual machine running **Windows 10 Education** to act as a client that could join the **SouthQuinn.local** domain.

I downloaded the Windows 10 ISO image and used VMware Workstation Pro to create the new virtual machine.

![Screenshot 14](Screenshots/Phase-1/014.png)

![Screenshot 15](Screenshots/Phase-1/015.png)

After creating the client, I returned to the Windows Server to check the network and DNS configuration needed for the client to join the domain.

**1. Configuring DNS on the server**

I used Command Prompt to configure and inspect the server's DNS settings. I set the preferred DNS server to **127.0.0.1** and added **8.8.8.8** as the alternate DNS server. I then ran **ipconfig /all**, which reported the server's IP address as **192.168.22.132**. To check connectivity, I pinged both **127.0.0.1** and **8.8.8.8**; both tests received replies with no packet loss.

![Screenshot 16](Screenshots/Phase-1/016.png)

**2. Configuring DNS on the Windows 10 client**

On the Windows 10 client, I opened the Ethernet adapter's IPv4 properties and entered the DNS server addresses manually.

I entered:

- Preferred DNS server: **192.168.22.132**
- Alternate DNS server: **8.8.8.8**

I set the preferred DNS address to the Windows Server because it hosts the DNS service for my domain.

![Screenshot 17](Screenshots/Phase-1/017.png)

**3. Testing network connectivity and DNS resolution**

I opened Command Prompt on the Windows 10 client and ran:

**nslookup southquinn.local**

The first lookup did not receive a response from the DNS server, so I checked basic connectivity to the domain controller using:

**ping 192.168.22.132**

The server responded successfully, with no packet loss.

After correcting the DNS configuration, I ran **nslookup southquinn.local** again. This time, the lookup successfully returned:

- Name: **southquinn.local**
- Address: **192.168.22.132**

The successful lookup confirmed that the client could resolve the domain name through the Windows Server.

![Screenshot 18](Screenshots/Phase-1/018.png)

**4. Joining the Windows 10 client to the domain**

I opened the System Properties window and selected the option to change the computer name or domain membership.

I entered **SouthQuinn.local** in the Domain field and clicked OK.

Windows requested an account with permission to join the domain. I entered the domain Administrator credentials.

A confirmation message appeared:

"Welcome to the SouthQuinn.local domain."

I then restarted the Windows 10 client to complete the domain-joining process.

![Screenshot 19](Screenshots/Phase-1/019.png)

![Screenshot 20](Screenshots/Phase-1/020.png)

**5. Signing in with a domain account**

After restarting, the Windows sign-in screen displayed the Other user option.

I entered the domain user account **michaelscott** and its password.

The sign-in screen showed that I was signing in to **SOUTHQUINN**. Windows then displayed the welcome message for Michael Scott.

This completed the domain-join process and confirmed that I could sign in to the Windows 10 client with a **SouthQuinn.local** user account.

![Screenshot 21](Screenshots/Phase-1/021.png)

![Screenshot 22](Screenshots/Phase-1/022.png)

With the client joined to the domain, I moved on to reviewing the GPOs created earlier and testing how they applied to the client.

**1. Organising Group Policy Objects**

I reviewed the Group Policy Objects (GPOs) in my Active Directory environment and organized them according to whether they were intended for computer or user settings.

The South Africa Computer OU contained the following GPO links:

- Account Lockout
- Disable USB Devices
- Password Policy

The South Africa Users OU contained:

- Desktop Wallpaper
- Drive Mapping
- Restrict Control Panel Access
- Wallpaper Policy

I also checked the security filtering and noted that **Authenticated Users** was listed.

![Screenshot 23](Screenshots/Phase-1/023.png)

**2. Moving the Newly Joined Client into its Designated OU**

After joining the Windows 10 client to **SouthQuinn.local**, I opened Active Directory Users and Computers and moved its computer account, **COMP01**, into the designated OU:

**South Africa → Computer**

I added the description **Shared Desktop** to identify the computer's intended role.

**3. Why This Is a Best Practice**

I organized computers and users into their appropriate Organizational Units (OUs) so that I could:

- Apply different Group Policies to different departments, users and computers.
- Keep the Active Directory structure organised.
- Simplify administration and policy management.
- Manage computers according to their location, department or purpose.
- Make it easier to apply consistent security settings across the organisation.

Placing newly joined computers in their designated OUs lets me manage them through the appropriate Group Policy structure instead of leaving them in the default Computers container. It also keeps the SouthQuinn.local environment organized as I add more client machines.

![Screenshot 24](Screenshots/Phase-1/024.png)

 

**Testing Group Policy on the Windows 10 Client**

1. **Testing the Restrict Control Panel Access GPO**

After organizing the client computer account, I tested the Group Policy settings from the Windows 10 client. I opened Windows Search and looked for Control Panel.

When I attempted to open Control Panel, Windows displayed a restriction message:

"This operation has been cancelled due to restrictions in effect on this computer. Please contact your system administrator."

The restriction appeared when I tried to open Control Panel, confirming that the policy was taking effect on the client. This showed me how I could enforce user restrictions centrally through Group Policy.

**Result:** The Control Panel restriction was successfully demonstrated on the Windows 10 client.

![Screenshot 25](Screenshots/Phase-1/025.png)

![Screenshot 26](Screenshots/Phase-1/026.png)

When a policy does not apply immediately, I can request an update from the client by running **gpupdate /force** in Command Prompt. This refreshes Group Policy without waiting for the next scheduled update.

1. Desktop Wallpaper Policy 

 I checked the desktop after signing in and confirmed that the tropical beach wallpaper was displayed. This showed how I could use Group Policy to keep the desktop appearance consistent across the Windows environment.

To make the wallpaper available over the network, I configured a shared folder on the server and granted the domain user Michael Scott **Read access**. On the client, I used **Windows + R** to open the wallpaper file through the UNC path **\WIN-2LAB5HARK\Wallpappers\southquinn.jpg**. This allowed the client to use the image stored on the server instead of relying on a local copy. Giving the user only the access needed also follows the principle of least privilege.

![Screenshot 27](Screenshots/Phase-1/027.png)

![Screenshot 28](Screenshots/Phase-1/028.png)

## Setting up File and Folder Sharing on the Windows Server

I reviewed the difference between local and network access, along with the permissions used to control access to shared resources. The main permissions I considered were Read, Write, Execute and Full Control. I also compared NTFS permissions, which can be applied to folders and their contents, with share permissions, which control access over the network. 

#### Sharing a folder with NTFS and share permissions

I wanted to share a folder from my Windows Server 2022 machine with domain users and access it from the Windows 10 client as a mapped network drive.

- Configuring the share

On the server, I used a folder named Shared on the C: drive. I opened its **Properties**, went to the **Sharing** tab and selected **Advanced Sharing**.

In the share permissions, I clicked **Add**, searched for “domain” and chose **Domain Users** from the list of matches. I allowed Domain Users **Read** access only, leaving Change and Full Control unticked. The Everyone group was also still listed in the permissions at this stage.

- Signing in on the client

I moved to the Windows 10 client and signed in with Michael Scott's user account.

- Mapping the network drive

In File Explorer, I opened **Map Network Drive**, selected the drive letter **S:** and entered the path to the share. I left **Reconnect at sign-in** unticked.

My first path was **\WIN-2LUPB5HKAR\SHARED**, which was missing a character from the server name. I corrected it to **\WIN-2ALUPB5HKAR\SHARED**. Running **hostname** in Command Prompt on the server confirmed the correct name.

- Results

The drive mapped successfully. I opened S: and confirmed that the shared folder was accessible. It also appeared under **Network locations** in **This PC** as SHARED (\\WIN-2ALUPB5HKAR) (S:).

What I learned

- The server name in a network path must be exact, and **hostname** is a quick way to check it.
- Granting permissions to a group such as Domain Users is simpler than adding each user individually.
- Share permissions control access over the network, and they work together with NTFS permissions on the Security tab. The more restrictive result applies.

![Screenshot 29](Screenshots/Phase-1/029.png)

![Screenshot 30](Screenshots/Phase-1/030.png)

![Screenshot 31](Screenshots/Phase-1/031.png)

---

### Network sharing:

For a more consistent approach, I used Group Policy to map the shared folder automatically for users. This makes the drive mapping easier to manage and avoids configuring the same drive manually on each client. 

I first shared a folder on the server and mapped it manually on the client. I then configured a Group Policy Preference to map the same drive for users. During testing, the S: drive appeared on the client but not when I checked from the server.

## Sharing the folder

I opened **Advanced Sharing** for the Shared folder on the server's C: drive. In the share permissions, I added **Domain Users** with **Read** access. The Everyone group was also still listed.

## Mapping the drive manually

On the client, I signed in as Micheal Scott and used **Map Network Drive** with the letter S:. My first path was **\WIN-2ALUPB5HKAR\SHARED**.

The drive mapped and appeared under **This PC**. The folder was empty. Running **hostname** on the server confirmed its name.

## Setting up Group Policy

I configured the mapping under **User Configuration > Preferences > Windows Settings > Drive Maps**, using the Update action, drive letter S: and the label SHARED. I left Reconnect unticked.

I had created earlier GPOs named Drive Mapping and Mapped Drives. I then used the **Mapping drives** GPO and linked it to the Users OUs in Kenya, Nigeria and South Africa, with security filtering set to Authenticated Users.

I then ran **gpupdate /force** on both machines. The client reported successful computer and user policy updates. The server also reported that its computer policy update had completed.

SHARED (S:) showed up on the client but not on the server. I ran **gpresult /scope:user /r** on the server as Administrator.

- The applied GPOs were Wallpapaer Policy and Restrict Control Panel Acccess. Mapping drives was not listed.
- The Administrator account is in the built-in Users container (**CN=Users**), not in any of the three linked Users OUs.

This explains why the policy did not apply to Administrator. A user policy follows the location of the user account, so this is expected with the current links. Administrator is already a member of Domain Users, and group membership alone does not bring an account into the GPO's scope.

![Screenshot 32](Screenshots/Phase-1/032.png)

![Screenshot 33](Screenshots/Phase-1/033.png)

![Screenshot 34](Screenshots/Phase-1/034.png)

![Screenshot 35](Screenshots/Phase-1/035.png)

### Implementing quotas and file screening using File Server Resource Manager

**Storage Quota**

I added the File Server Resource Manager role service to the server and created a quota on **C:\Shared**, the folder used by the mapped drive. I set a hard limit of 100 MB and used the description "Max Storage For S: drive". A hard quota prevents users from saving additional data once the limit is reached.

Storage quotas are a best practice because they stop one user from filling the disk at everyone else's expense. This is especially important here because the shared folder is on the same volume as the operating system. Quotas also encourage users to keep only what they need and make storage and backups easier to plan.

![Screenshot 36](Screenshots/Phase-1/036.png)

![Screenshot 37](Screenshots/Phase-1/037.png)

**File Type Restriction**

I created an active file screen on **C:\Shared** using a template named SHARED. The screen blocks audio and video files, images, executables, compressed files and web page files from being saved in the folder.

File type restrictions are a best practice because they keep the share for its intended purpose and save space that personal media would otherwise take up. Blocking executable and compressed files can also reduce the risk of malware spreading through the share. File screening relies mainly on file names and extensions, so it works alongside antivirus and access permissions rather than replacing them.

![Screenshot 38](Screenshots/Phase-1/038.png)

---

## I then moved on to configuring additional domain security policies:

Essential security measures for all computers at SouthQuinn.local

1. I edited the Default Domain Policy so that the password requirements would apply across the domain. I configured the password settings to strengthen account security.

![Screenshot 39](Screenshots/Phase-1/039.png)

I tested the password policy from the Windows 10 client.

I selected **Other user** and attempted to sign in to a domain account using a deliberately weak password. The policy rejected the password, as expected.

![Screenshot 40](Screenshots/Phase-1/040.png)

![Screenshot 41](Screenshots/Phase-1/041.png)

After entering a password that met the configured requirements, I was able to change the password and sign in.

![Screenshot 42](Screenshots/Phase-1/042.png)

![Screenshot 43](Screenshots/Phase-1/043.png)

1.  Account Lockout Policy Configuration
- I used a low lockout threshold to make repeated password-guessing attempts more difficult.

![Screenshot 44](Screenshots/Phase-1/044.png)

 

After three incorrect password attempts, the domain locked the client account, demonstrating the account lockout policy.

![Screenshot 45](Screenshots/Phase-1/045.png)

1. Use Rights Asseignment
- Restricting certain user groups from performing tasks, remote desktop services and more.
- In this User Rights GPO I restricted the Human Resources group from logging on locally.
- I also enabled the IT group to use Remote Desktop Services.

![Screenshot 46](Screenshots/Phase-1/046.png)

I tested the restriction by attempting to sign in to the server with a non-administrative account. Windows denied the sign-in, which was consistent with the user-rights policy I had configured.

![Screenshot 47](Screenshots/Phase-1/047.png)

Setting Different Password Policies for Different user groups using AD Administrative Centre

Fine-Grained Password Policies: 

I configured the IT Password Policy (ITPasswordPolicy) with a precedence of 1 and applied it to the IT, IT Kenya, and IT Nigeria groups. I enabled the minimum password length requirement of 15 characters, password complexity, and password history to remember the last five passwords. I also configured the minimum password age to one day and the maximum password age to 42 days, requiring users to change their passwords after this period. Additionally, I enabled the account lockout policy to lock accounts after three consecutive failed login attempts, with the failed login attempt counter resetting after 30 minutes and accounts remaining locked for 30 minutes. Reversible password encryption remains disabled, and protection against accidental deletion is enabled.

![Screenshot 48](Screenshots/Phase-1/048.png)

## Service Accounts

I then created a service account. **Service accounts** are used by applications and services to perform automated tasks without relying on an individual's everyday user account.

Simple characteristics:

1. **Non-human accounts:** Used by applications and services rather than individual users.
2. **Automation:** Run scheduled tasks and background processes.
3. **Authentication:** Use credentials to access systems and resources.
4. **Permissions:** Assigned specific permissions required to perform their tasks.
5. **Security:** Should have strong passwords and restricted access.
6. **Monitoring:** Their activities should be monitored and audited.
7. **Password management:** Passwords should be managed securely and changed when necessary.
8. **Limited access:** Should follow the principle of least privilege.

#### For this part of the project, I configured a service account to display a specific webpage on the client machine:

- It will use a Service Account as login account
- The account will automatically login when the computer is rebooted
- The web browser will start up automatically once logged in in full screen
- The computer will be set up to always be on
- Logon will be restricted for the Service account

I created a new OU named **Service Accounts** and added a user account called **Website Login** inside it.

![Screenshot 49](Screenshots/Phase-1/049.png)

I signed in to the client using the new service account and installed the Sysinternals Suite. I used its Autologon utility to configure automatic sign-in for the account.

![Screenshot 50](Screenshots/Phase-1/050.png)

I launched the Autologon utility and configured the client to sign in to the service account automatically when it restarted.

![Screenshot 51](Screenshots/Phase-1/051.png)

![Screenshot 52](Screenshots/Phase-1/052.png)

I restarted the client to test the configuration. It signed in automatically using the service account.

![Screenshot 53](Screenshots/Phase-1/053.png)

![Screenshot 54](Screenshots/Phase-1/054.png)

I then configured the browser to open the webpage automatically when the service account signed in.

![Screenshot 55](Screenshots/Phase-1/055.png)

![Screenshot 56](Screenshots/Phase-1/056.png)

I used Claude AI to help create a webpage for the fictional company.

![Screenshot 57](Screenshots/Phase-1/057.png)

![Screenshot 58](Screenshots/Phase-1/058.png)

![Screenshot 59](Screenshots/Phase-1/059.png)

![Screenshot 60](Screenshots/Phase-1/060.png)

I relaunched the browser and confirmed that the webpage opened automatically.

I also configured the browser to open the webpage in full-screen mode.

![Screenshot 61](Screenshots/Phase-1/061.png)

After restarting the client, the service account signed in automatically and the browser opened the webpage in the configured mode.

![Screenshot 62](Screenshots/Phase-1/062.png)

![Screenshot 63](Screenshots/Phase-1/063.png)

![Screenshot 64](Screenshots/Phase-1/064.png)

![Screenshot 65](Screenshots/Phase-1/065.png)

Finally, I created a Group Policy Object (GPO) named **Restrict Logon to Service Account** and linked it to the Computer OUs in South Africa, Kenya and Nigeria. I enabled and enforced the GPO links across all three locations. To test the policy, I attempted to sign in using Michael Scott's account. Windows blocked the sign-in and displayed a message that the sign-in method was not allowed, confirming that the restriction was taking effect.

![Screenshot 66](Screenshots/Phase-1/066.png)

![Screenshot 67](Screenshots/Phase-1/067.png)

---

## Phase 2: Active Directory Administration Using PowerShell

In this phase, I use PowerShell to extend my Active Directory administration beyond the graphical tools used earlier. The goal is to create and organise directory objects, manage user accounts and departmental security groups, and administer Group Policy from a domain-connected Windows client. I verify each change with PowerShell queries so that I can confirm where objects are stored, whether accounts are enabled, which users belong to each group, and whether the intended policies are linked and applied.

The additional tools introduced in this phase are:

- **Windows PowerShell ISE** to write and run the administration commands.
- **ActiveDirectory PowerShell module** to create, inspect and manage Organizational Units, user accounts and security groups.
- **RSAT Active Directory Domain Services and Lightweight Directory Services Tools** to make Active Directory administration available from the Windows client.
- **GroupPolicy PowerShell module** and the **RSAT Group Policy Management Tools** to inspect, create and link Group Policy Objects remotely.

I prepared the Windows client for remote Active Directory administration by checking its version with **Get-ComputerInfo**. This identified it as Windows 10 Education, version 2009, OS build 19045. I then added the Active Directory RSAT capability and checked the optional-feature installation status. This made the Active Directory Domain Services and Lightweight Directory Services tools available on the client, allowing me to manage the domain without carrying out every task directly on the server.

![Screenshot 68](Screenshots/Phase-2/068.png)

![Screenshot 69](Screenshots/Phase-2/069.png)

![Screenshot 70](Screenshots/Phase-2/070.png)

![Screenshot 71](Screenshots/Phase-2/071.png)

Once the tools were in place, I opened an elevated PowerShell session and imported the Active Directory module with **Import-Module ActiveDirectory**. I then ran **Get-ADDomain** to inspect the domain information. The output confirmed that the domain name was **SouthQuinn.local**, the distinguished name was **DC=SouthQuinn,DC=local**, and the domain controller reported in the output was **WIN-2ALUPB5HKAR.SouthQuinn.local**. I also queried the domain's Organizational Units with **Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName**. This allowed me to inspect the existing OU hierarchy for South Africa, Nigeria and Kenya, including their Computer, Users, Server and departmental OUs, as well as the Service Accounts OU.

![Screenshot 72](Screenshots/Phase-2/072.png)

![Screenshot 73](Screenshots/Phase-2/073.png)

After inspecting the existing structure, I created a new top-level OU for the fictional company Dunder Mifflin. I used the domain distinguished name as the parent path and supplied a description to identify the OU as having been created with PowerShell for the home lab. My first command attempt returned a parameter error because I used an unsupported parameter name. I corrected the command and tried again; PowerShell then reported that an object with that name was already in use. I queried the OU to inspect the existing object and confirmed that **Dunder Mifflin** existed at **OU=Dunder Mifflin,DC=SouthQuinn,DC=local**. The later verification output also showed the description and that protection against accidental deletion was enabled. I therefore treated the OU as created and verified, rather than repeatedly creating it.

![Screenshot 74](Screenshots/Phase-2/074.png)

![Screenshot 75](Screenshots/Phase-2/075.png)

With the Dunder Mifflin OU available, I created user accounts inside it using **New-ADUser**. I created accounts for **Dwight Schrute**, **Jim Halpert**, **Pam Beesly**, **Kevin Malone** and **Michael Scott**, supplying their names, logon names and role titles. I initially created the accounts in a disabled state using **-Enabled $false**, then set their passwords and enabled them. I checked each account's properties and confirmed its **Enabled** status. The verification confirmed that the accounts were enabled after I corrected the command syntax and used the Active Directory module's **Set-ADAccountPassword** cmdlet correctly.

![Screenshot 76](Screenshots/Phase-2/076.png)

![Screenshot 77](Screenshots/Phase-2/077.png)

![Screenshot 78](Screenshots/Phase-2/078.png)

![Screenshot 79](Screenshots/Phase-2/079.png)

![Screenshot 80](Screenshots/Phase-2/080.png)

During this process, I encountered several command and password errors. I used a command name that PowerShell did not recognise, supplied an incorrect parameter to **Set-ADAccountPassword**, and tried to enable an account with a password that did not meet the domain's length, complexity or history requirements. I used **Get-Command Set-ADAccountPassword** to check the correct cmdlet syntax and parameters, then repeated the password-setting and account-enabling steps. After correcting the commands and using passwords that met the domain policy, I successfully enabled the accounts. Working through these errors helped me become more familiar with the Active Directory cmdlets and how to troubleshoot them.

![Screenshot 81](Screenshots/Phase-2/081.png)

![Screenshot 82](Screenshots/Phase-2/082.png)

With the initial OU and user accounts in place, I continued by organizing the Dunder Mifflin users into departmental OUs, creating security groups and assigning users to the appropriate groups. I used PowerShell queries to check the directory changes and then moved on to the department-specific Group Policy configurations.

I started by checking the existing OU structure before adding the departmental OUs.

![Screenshot 83](Screenshots/Phase-2/083.png)

I used **Dunder Mifflin** as the parent OU and created a child OU named **Management**.

![Screenshot 84](Screenshots/Phase-2/084.png)

To create the remaining OUs more efficiently, I used a PowerShell loop instead of entering a separate creation command for each OU. 

![Screenshot 85](Screenshots/Phase-2/085.png)

This brought the total number of OUs inside Dunder Mifflin to six. 

![Screenshot 86](Screenshots/Phase-2/086.png)

I then moved the user accounts I had created earlier into their departmental OUs, starting with Michael Scott in Management. 

![Screenshot 87](Screenshots/Phase-2/087.png)

After moving Michael, I checked his location. The distinguished name was not displayed in the format I expected, so I adjusted my query to return the required property and confirm his OU path.

![Screenshot 88](Screenshots/Phase-2/088.png)

I used a PowerShell loop to move Jim, Dwight, Stanley and Phyllis into the Sales OU.

![Screenshot 89](Screenshots/Phase-2/089.png)

I encountered the same display issue when checking their locations. I specified the distinguished name property in the query so PowerShell returned the OU paths. 

![Screenshot 90](Screenshots/Phase-2/090.png)

After moving the four Sales users, I continued with the remaining accounts and checked their OU locations. 

![Screenshot 91](Screenshots/Phase-2/091.png)

I moved Pam Beesly into the IT OU, reflecting her role in the fictional company. 

![Screenshot 92](Screenshots/Phase-2/092.png)

I moved Toby into the Human Resources OU.

![Screenshot 93](Screenshots/Phase-2/093.png)

Once I had moved the accounts, I used a PowerShell loop to check that each user was in the intended OU.

![Screenshot 94](Screenshots/Phase-2/094.png)

I then created departmental security groups. I used Global Security Groups to organize users by department and make it easier to assign permissions to groups rather than to individual accounts. 

![Screenshot 95](Screenshots/Phase-2/095.png)

While creating the security groups, I initially entered the wrong path for the Groups OU. As a result, the OU was not created and the groups I created were placed elsewhere in the directory. I located those groups, created the Groups OU in the correct location and moved the existing groups into it before creating the remaining groups. I also shortened the sAMAccountName values to keep the naming convention consistent.

![Screenshot 96](Screenshots/Phase-2/096.png)

I assigned the 10 employee accounts to their respective departmental Global Security groups and verified their memberships with Get-ADGroupMember. Michael Scott is in Management; Dwight Schrute, Jim Halpert, Stanley Hudson and Phyllis are in Sales; Angela Martin, Kevin Malone and Oscar Martinez are in Accounting; Toby is in Human Resources; and Pam Beesly is in IT. The Warehouse group remains empty.

![Screenshot 97](Screenshots/Phase-2/097.png)

I next prepared the Windows 10 client for remote Group Policy administration by checking the availability of the RSAT Group Policy Management Tools and the GroupPolicy PowerShell module.

I added the RSAT Group Policy Management Tools to the Windows client so I could inspect and manage domain GPOs remotely instead of carrying out every task on the domain controller.

![Screenshot 98](Screenshots/Phase-2/098.png)

I imported the GroupPolicy module and queried the available cmdlets to confirm that the Group Policy commands were accessible. 

![Screenshot 99](Screenshots/Phase-2/099.png)

I retrieved the existing GPOs and reviewed their details before creating new policies. This gave me a baseline of the current configuration and helped me avoid creating duplicate policies. 

![Screenshot 100](Screenshots/Phase-2/100.png)

 
I also checked the target OUs for existing GPO links. The query returned no linked GPOs for those OUs, giving me a clear starting point for the department-specific policies.

![Screenshot 101](Screenshots/Phase-2/101.png)

I created the first department-specific GPO and linked it to the relevant OU. 

![Screenshot 102](Screenshots/Phase-2/102.png)

![Screenshot 103](Screenshots/Phase-2/103.png)

I configured the first policy to restrict users in the Management OU from accessing Control Panel and PC settings. I applied it through an OU-linked GPO so the restriction could be managed centrally for the department rather than configured separately on each computer. 

![Screenshot 104](Screenshots/Phase-2/104.png)

I signed out and signed back in as **mscott** to test the policy. 

![Screenshot 105](Screenshots/Phase-2/105.png)

Logging In

![Screenshot 106](Screenshots/Phase-2/106.png)

The policy worked as configured.

To identify the policy responsible for the restriction, I ran **gpresult /scope:user /r** in Command Prompt. The results listed the Management GPO, confirming that the intended policy was applied. 

![Screenshot 107](Screenshots/Phase-2/107.png)

I created a separate GPO for users in the Sales OU. Keeping the Sales and Management policies separate allows me to target settings to each department and make changes without affecting the other. 

![Screenshot 108](Screenshots/Phase-2/108.png)

![Screenshot 109](Screenshots/Phase-2/109.png)

![Screenshot 110](Screenshots/Phase-2/110.png)

I also configured a GPO to restrict removable storage for Sales workstations. The department handles customer information, so limiting the use of USB storage helps reduce the risk of data being copied outside the organization or malicious files being introduced through removable devices. The intended configuration allows users to read files from removable storage but prevents them from writing or copying files to it.

![Screenshot 111](Screenshots/Phase-2/111.png)

I linked the removable-storage policy to the Sales OU. I then created a separate Wallpaper GPO for the Accounting OU to give users in that department a consistent desktop background that I could manage centrally. 

![Screenshot 112](Screenshots/Phase-2/112.png)

![Screenshot 113](Screenshots/Phase-2/113.png)

![Screenshot 114](Screenshots/Phase-2/114.png)

![Screenshot 115](Screenshots/Phase-2/115.png)

![Screenshot 116](Screenshots/Phase-2/116.png)

![Screenshot 117](Screenshots/Phase-2/117.png)

I signed in as Kevin Malone, whose account is in the Accounting OU, to test the Wallpaper GPO. 

![Screenshot 118](Screenshots/Phase-2/118.png)

When I signed in as Kevin, the previous domain wallpaper appeared instead of the Accounting wallpaper. I ran **gpresult /scope:user /r** and found that the older domain GPO was taking precedence over the Accounting Wallpaper GPO. This helped me understand that linking a GPO does not guarantee that its settings will take effect when another applicable GPO configures the same setting. I returned to the server, reviewed the linked policies and their order, and identified the precedence conflict. The Accounting GPO's Enforced status was set to False, so I adjusted the link order to give it higher precedence.

![Screenshot 119](Screenshots/Phase-2/119.png)

I changed the link order of the **Accounting_Wallpaper** GPO to **1**, giving it the highest precedence among the linked policies. 

![Screenshot 120](Screenshots/Phase-2/120.png)

I signed in again as Kevin Malone and restarted the client. The Accounting wallpaper appeared, confirming that changing the GPO link order resolved the conflict and that the intended policy was now taking effect. 

![Screenshot 121](Screenshots/Phase-2/121.png)

![Screenshot 122](Screenshots/Phase-2/122.png)

---

## Phase 3 : PowerShell Helpdesk Diagnostics Script

For the final phase of my SouthQuinn.local project, I developed a PowerShell helpdesk diagnostics script for my Windows 10 domain client, COMP01. The goal is to bring several first-line troubleshooting checks into one repeatable process. In a real support environment, this can help a technician collect consistent information before deciding whether an issue is related to the computer, its network configuration, Active Directory connectivity, Windows services or available storage.

The script is designed to:

- Identify the computer, logged-in user, operating system and domain membership.
- Display the client's network configuration and test DNS resolution against the domain controller.
- Test TCP connectivity to selected services used by domain clients.
- Check local disk capacity and report low free space.
- Check the state of selected Windows services.
- Retrieve recent critical errors from the Windows System event log.
- Save the diagnostic output in a timestamped report for later review.

I tested the script on COMP01. It is intended to be read-only: it gathers information and reports findings without changing network settings, restarting services or attempting repairs. The results are initial troubleshooting evidence, not a complete health assessment of the computer or domain.

I created a folder named **HelpdeskScript** on the client's Desktop to keep the PowerShell script and its generated reports together. I saved the script as **Get-HelpdeskDiagnostics.ps1** Keeping the script and output in a dedicated folder makes it easier to locate, run and review the diagnostics without mixing them with unrelated files.

![Screenshot 123](Screenshots/Phase-3/123.png)

I used Windows PowerShell ISE to build and run the **.ps1** file. PowerShell ISE is suitable for this because it can query Windows management information, inspect network configuration, test connections and read event logs using built-in cmdlets. I added the script in separate sections so that each diagnostic check could be tested and verified before moving on.

![Screenshot 124](Screenshots/Phase-3/124.png)

![Screenshot 125](Screenshots/Phase-3/125.png)

The first section collects the computer and user context using **Win32_ComputerSystem** and **Win32_OperatingSystem**. This information is useful at the start of a support call because it identifies which device is being investigated, who is signed in, whether the computer is domain-joined, which Windows version it is running and when it last started. On COMP01, the output identified the computer as **COMP01**, showed the signed-in account as **SOUTHQUINN\Administrator**, confirmed membership of **SouthQuinn.local** and reported Windows 10 Education. This establishes the basic identity and operating-system context for the remaining checks.

The second section uses **Get-NetIPConfiguration** to collect the active IPv4 network configuration. This helps confirm that the client has an address, a default gateway and the expected DNS servers before investigating domain or internet connectivity. COMP01 reported IPv4 address **192.168.22.134**, gateway **192.168.22.2** and DNS servers **192.168.22.132** and **8.8.8.8**. The first DNS address is the lab domain controller. I noted the public alternate DNS address because domain clients should normally rely on internal DNS for Active Directory records; using an external DNS server as an alternate can lead to inconsistent domain name resolution. External name resolution is better handled through DNS forwarders configured on the internal DNS server.

![Screenshot 126](Screenshots/Phase-3/126.png)

The third section checks whether the client can resolve the domain name and the domain controller's fully qualified domain name. DNS is essential to Active Directory because clients use DNS records to locate domain services. My first default lookup returned a name-not-found error, so I tested the records directly against the domain controller at **192.168.22.132**. Both **SouthQuinn.local** and **WIN-2ALUPB5HKAR.SouthQuinn.local** then resolved to **192.168.22.132**. I updated the script to specify the internal DNS server explicitly, making the test consistent with the lab's intended DNS configuration. This confirmed that the records existed and could be resolved by the domain controller's DNS service.

![Screenshot 127](Screenshots/Phase-3/127.png)

The fourth section tests TCP connectivity from COMP01 to the domain controller on ports used by common domain services. Port 53 is used for DNS, 88 for Kerberos authentication, 389 for LDAP directory access and 445 for SMB file and network-share access. These checks help narrow down connectivity problems by testing individual service ports rather than relying only on a ping response. All four tests returned **PASS** on COMP01. This shows that TCP connections to those ports succeeded at the time of testing.

![Screenshot 128](Screenshots/Phase-3/128.png)

COMP01 can establish TCP connections to the domain controller on the ports tested.

The fifth section checks fixed local disks using **Win32_LogicalDisk** and calculates the percentage of free capacity. Low disk space can prevent Windows updates, application installations, temporary files and normal system operations from completing successfully. COMP01's C: drive had approximately 29.68 GB total capacity and only 0.25 GB free, equal to about 0.86% available space. The script correctly displayed a low-disk-space warning. This was a real issue identified during testing and demonstrates how the script can highlight a condition that should be investigated by a technician. I did not make cleanup changes as part of this read-only diagnostic exercise.

![Screenshot 129](Screenshots/Phase-3/129.png)

The sixth section checks the status of four Windows services that support common client functions: **Dnscache** (DNS Client), **Netlogon** (domain authentication and secure-channel functions), **LanmanWorkstation** (client access to network shares) and **Dhcp** (automatic network configuration when DHCP is used). A stopped service is not automatically a fault in every situation, so the result must be interpreted in the context of the computer's configuration. During this test, all four services were running on COMP01.

![Screenshot 130](Screenshots/Phase-3/130.png)

The seventh section queries the Windows System event log for recent critical/error-level events from the previous 24 hours, limiting the displayed results to the latest ten entries. Event logs provide supporting evidence when a user reports application, service, startup or system problems. COMP01 returned events 10005, 7000 and 7009 relating to the Microsoft Copilot Elevation Service failing to start within the expected time. These entries were recorded for investigation, but they do not by themselves show an Active Directory or domain connectivity failure. The script reports the events rather than attempting to restart or repair the service.

![Screenshot 131](Screenshots/Phase-3/131.png)

Finally, I used PowerShell's **Start-Transcript** and **Stop-Transcript** cmdlets to capture the script's console output in a text report. The report is saved in a dedicated **Reports** folder with a timestamp in its filename, which helps distinguish separate diagnostic runs and gives a technician an output that can be reviewed after the script finishes. The transcript records what the script displayed; it does not replace reviewing the underlying event details or investigating any warnings.

![Screenshot 132](Screenshots/Phase-3/132.png)

![Screenshot 133](Screenshots/Phase-3/133.png)

![Screenshot 134](Screenshots/Phase-3/134.png)

![Screenshot 135](Screenshots/Phase-3/135.png)

![Screenshot 136](Screenshots/Phase-3/136.png)

This project has given me practical experience in building and managing an Active Directory domain, administering users, groups and Group Policy, and using PowerShell to automate helpdesk diagnostics. Working through several configuration problems and troubleshooting errors helped me understand how these technologies work, as well as how to verify and resolve problems in a domain environment. Overall, I gained a stronger understanding of Windows Server administration and IT support, and a better idea of how these skills apply in a real-world environment.

**THE END!**