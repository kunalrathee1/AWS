# UI/UX Design Specification: VetCare Animal Healthcare Cloud
## Designer: Senior UI/UX Designer

This document outlines the design system and user interface strategy for the VetCare platform, adopting an **AWS Console-inspired** aesthetic: functional, data-centric, and premium.

---

### 1. Design Overview
The VetCare UI is built on the **"Density-First"** principle, providing power users (vets, admins) with maximum information while maintaining a clean, navigable hierarchy. It utilizes a glassmorphic dark theme by default, with a high-contrast light mode available for clinical settings.

---

### 2. Branding & Color Palette
Inspired by the AWS color system but elevated for a modern healthcare feel:

*   **Primary (Night Blue):** `#0F172A` (Background & Sidebar)
*   **Secondary (Sunset Orange):** `#FF9900` (Primary Actions & Brand)
*   **Accent (Aurora Blue):** `#3B82F6` (Charts & Links)
*   **Success:** `#10B981` | **Warning:** `#F59E0B` | **Critical:** `#EF4444`
*   **Typography:** *Inter* for body text; *Outfit* for headers.

---

### 3. Layout Structure
The interface follows a consistent 3-pane layout:
1.  **Global Header:**
    *   Search Bar (Command + K) for Animals, Records, and Help.
    *   Region Switcher (e.g., US-East-1 vs. EU-West-1).
    *   Account & Notifications (Action bell with count).
2.  **Left Navigation (Sidebar):**
    *   Collapsible icons with text labels.
    *   Grouped categories (Clinical, Management, Infrastructure).
3.  **Main Content Area:**
    *   Breadcrumbs for deep navigation.
    *   Action Toolbar (e.g., "Add Pet", "Schedule Appointment").
    *   Dynamic Dashboard widgets.

---

### 4. Page-Specific Wireframes

#### 4.1 Login Page
*   **Center Card:** Minimalist glassmorphic entry.
*   **Auth Methods:** SSO (AWS IAM/Active Directory), MFA required.
*   **Background:** Subtle animated node-link visualization representing the global cloud.

#### 4.2 Main Dashboard (The "Control Plane")
*   **KPI Strip:** Total Animals, Today's Appointments, Revenue (MTD), Active Alerts.
*   **Vitals Chart:** Real-time line chart for prioritized ICU patients.
*   **Recent Activity:** Scrollable list of status changes (e.g., "Max checked into Surgery").

#### 4.3 Monitoring & Executive Dashboards
*   **Heat Maps:** Visualizing appointment density across different veterinary centers.
*   **Financial Velocity Chart:** Stacked area charts showing revenue streams (Surgery vs. Vaccination vs. Pharmacy).
*   **SLA Monitor:** Real-time regional health status via CloudWatch widgets.

---

### 5. Interaction Design (Micro-animations)
*   **Stat Pulse:** KPI cards subtly pulse when data refreshes via WebSocket.
*   **Hover States:** Cards elevate slightly with a soft blue glow.
*   **Loading:** Skeleton screens that mimic the AWS Management Console loading state.

---

### 6. Responsive Design Guidelines
*   **Desktop (1440px+):** Full 3-pane layout, data-dense tables.
*   **Tablet (768px - 1024px):** Collapsed sidebar (icons only), grid-to-list view transformation.
*   **Mobile (< 768px):** Bottom navigation for core actions (Search, Appointments, Scan QR), card-based medical records.

---

### 7. Virtual Mockup
Below is a high-fidelity representation of the **Dashboard Overview** page:

!