# Market Monitor Agent - Agent Spec

## 1. Purpose & Scope

The Market Monitor Agent helps financial advisors respond to real-time market events by detecting alerts, identifying impacted clients, generating personalized advisory messages, and dispatching notifications through multiple channels (WhatsApp, Email, SMS, In-App).

**Target Users:** Financial advisors using FSC Mobile and API integrations  
**Primary Channel:** In-App (FSC Mobile), API  
**Model:** Einstein (GPT-4o via OpenAI/Anthropic)  
**Language:** English (India)

## 2. Configuration

- **Agent Type:** `AgentforceEmployeeAgent` (internal advisor tool, not customer-facing)
- **Default Agent User:** N/A — employee agent
- **Permissions Verified:** Pending deployment

## 3. Behavioral Intent

The agent enables advisors to:
1. **Detect** active market alerts (index movements, sector impacts)
2. **Segment** clients by exposure and risk profile
3. **Generate** personalized advisory messages using AI
4. **Dispatch** communications via preferred channels

The agent orchestrates a hub-and-spoke workflow where advisors can execute each capability independently or in sequence.

## 4. Topic Map

```mermaid
flowchart TD
    Start[topic_selector] -->|handoff| MA[Market_Alert_Detection]
    Start -->|handoff| CS[Client_Segmentation]
    Start -->|handoff| AG[Advisory_Generation]
    Start -->|handoff| MCD[Multi_Channel_Dispatch]
    Start -->|handoff| OT[off_topic]
    Start -->|handoff| AQ[ambiguous_question]
    
    MA -->|handoff| Start
    CS -->|handoff| Start
    AG -->|handoff| Start
    MCD -->|handoff| Start
    OT -->|handoff| Start
    AQ -->|handoff| Start
    
    style Start fill:#e1f5ff
    style MA fill:#fff4e1
    style CS fill:#fff4e1
    style AG fill:#fff4e1
    style MCD fill:#fff4e1
    style OT fill:#ffe1e1
    style AQ fill:#ffe1e1
```

**Architecture Pattern:** Hub-and-Spoke  
**Hub:** `topic_selector` (entry point)  
**Spokes:** 4 domain topics + 2 guardrail topics

## 5. Topics

### topic_selector (Hub)
**Role:** Entry point that routes to domain topics  
**Transitions:** Handoffs to all domain and guardrail topics  
**Actions:** 6 transition actions  
**Variables Read:** None  
**Variables Set:** None

### Market_Alert_Detection (Domain)
**Role:** Show active market alerts  
**Trigger Phrases:** "Show me today's alerts", "What triggered?", "Market alerts"  
**Actions:** `get_active_alerts` (Apex)  
**Variables Read:** None  
**Variables Set:** None  
**Transitions:** Returns to `topic_selector`

### Client_Segmentation (Domain)
**Role:** Identify clients impacted by market events  
**Trigger Phrases:** "Who is impacted?", "List affected clients", "Show clients"  
**Actions:** `get_impacted_clients` (Apex)  
**Variables Read:** None  
**Variables Set:** None  
**Transitions:** Returns to `topic_selector`

### Advisory_Generation (Domain)
**Role:** Generate personalized advisory messages using AI  
**Trigger Phrases:** "Draft message", "Generate advisory", "Create notification"  
**Actions:** `generate_advisory` (Prompt Template)  
**Variables Read:** None  
**Variables Set:** None  
**Transitions:** Returns to `topic_selector`

### Multi_Channel_Dispatch (Domain)
**Role:** Send notifications via WhatsApp, Email, SMS, or In-App  
**Trigger Phrases:** "Send to all", "Notify Ananya via WhatsApp", "Dispatch alerts"  
**Actions:** `dispatch_notifications` (Flow)  
**Variables Read:** None  
**Variables Set:** None  
**Transitions:** Returns to `topic_selector`

### off_topic (Guardrail)
**Role:** Redirect off-topic requests  
**Actions:** None (instructions only)  
**Transitions:** Returns to `topic_selector`

### ambiguous_question (Guardrail)
**Role:** Ask for clarification on vague requests  
**Actions:** None (instructions only)  
**Transitions:** Returns to `topic_selector`

## 6. Actions & Backing Logic

### Action 1: get_active_alerts
- **Topic:** Market_Alert_Detection
- **Backing:** Apex class `GetActiveMarketAlerts` (NEEDS STUB)
- **Target:** `apex://GetActiveMarketAlerts`
- **Description:** Retrieves active market alerts from Market_Alert__c
- **Inputs:** None
- **Outputs:**
  - `alerts`: list[object] - Collection of alert records
    - `complex_data_type_name`: `@apexClassType/c__GetActiveMarketAlerts$AlertInfo`
    - `filter_from_agent`: False (visible to user)
- **Requirements:** Query Market_Alert__c WHERE Is_Active__c = true, return Index_Name__c, Change_Pct__c, Severity__c, Affected_Sector__c, Event_Time__c, Impacted_Client_Count__c
- **Status:** NEEDS STUB

### Action 2: get_impacted_clients
- **Topic:** Client_Segmentation
- **Backing:** Apex class `GetImpactedClients` (NEEDS STUB)
- **Target:** `apex://GetImpactedClients`
- **Description:** Identifies clients impacted by market events based on holdings
- **Inputs:**
  - `sector`: string (optional) - Filter by affected sector
  - `severityThreshold`: string (optional) - Minimum impact severity (High, Medium, Low)
- **Outputs:**
  - `clients`: list[object] - Collection of impacted client records
    - `complex_data_type_name`: `@apexClassType/c__GetImpactedClients$ClientInfo`
    - `filter_from_agent`: False (visible to user)
- **Requirements:** Query Contact with related FinancialHolding__c records, join with Market_Alert__c by sector, return Contact Name, Total_AUM__c, Risk_Profile__c, Preferred_Channel__c, Impact_Severity__c, IT_Sector_Exposure_Pct__c
- **Status:** NEEDS STUB

### Action 3: generate_advisory
- **Topic:** Advisory_Generation
- **Backing:** Einstein Prompt Template `Market_Advisory_Template` (NEEDS CREATION)
- **Target:** `prompt://Market_Advisory_Template`
- **Description:** Generates personalized advisory message using AI
- **Inputs:**
  - `clientName`: string (required) - Client's name
  - `marketEvent`: string (required) - Description of market event
  - `impactSeverity`: string (required) - Impact level (High, Medium, Low)
  - `riskProfile`: string (required) - Client's risk profile
- **Outputs:**
  - `advisoryMessage`: string - Generated advisory text
    - `filter_from_agent`: False (visible to user)
- **Requirements:** Prompt template that accepts client context and generates personalized, professional advisory message
- **Status:** NEEDS CREATION

### Action 4: dispatch_notifications
- **Topic:** Multi_Channel_Dispatch
- **Backing:** Flow `Market_Advisory_Dispatch_Flow` (NEEDS CREATION)
- **Target:** `flow://Market_Advisory_Dispatch_Flow`
- **Description:** Sends notifications via multiple channels
- **Inputs:**
  - `contactId`: string (required) - Contact record ID
  - `message`: string (required) - Advisory message to send
  - `channel`: string (required) - Preferred channel (WhatsApp, Email, SMS, In-App)
- **Outputs:**
  - `success`: boolean - Whether notification was sent successfully
    - `filter_from_agent`: True (internal flag)
  - `confirmationMessage`: string - User-facing confirmation
    - `filter_from_agent`: False (visible to user)
- **Requirements:** Autolaunched Flow that routes messages to appropriate channel handler, updates Last_Advisory_Sent__c on Contact
- **Status:** NEEDS CREATION

## 7. Variables

No persistent variables required. The agent operates in stateless request-response mode where each topic handles its domain independently.

## 8. Gating Logic

**No gating required.** All topics are accessible to financial advisors without preconditions. Each topic's actions are always available when the topic is active.

## 9. Custom Objects Discovered

The following custom objects exist in the project and contain relevant data:

1. **Market_Alert__c** - Stores market event alerts
   - Fields: Index_Name__c, Change_Pct__c, Severity__c, Affected_Sector__c, Event_Time__c, Is_Active__c, Impacted_Client_Count__c

2. **Contact** - Standard object with custom fields for client management
   - Custom Fields: Total_AUM__c, Risk_Profile__c, Preferred_Channel__c, WhatsApp_OptIn__c, Last_Advisory_Sent__c, Agentforce_Segment__c, Impact_Severity__c, IT_Sector_Exposure_Pct__c

3. **FinancialHolding__c** - Client portfolio holdings
   - Fields: Sector__c, Market_Impact_Flag__c, Impact_Severity__c, Unrealised_PnL__c, CurrentValue__c

4. **FinancialAccount__c** - Client account information

5. **FinancialGoal__c** - Client financial goals

6. **Trade_Approval__c** - Trade approval records

7. **Client_Impact__c** - Client impact tracking (purpose unclear, needs investigation)

## 10. Flow Control Summary

**Deterministic:** None required - all topics are freely accessible  
**Subjective:** Instructions guide conversational tone and response formatting

## 11. Anti-Pattern Prevention

- **Action Loops:** Each action has explicit post-action instructions to present results and return to hub
- **Variable Pollution:** No mutable variables used
- **Naming Conflicts:** All action names are unique and descriptive
- **Output Visibility:** All user-requested data has `filter_from_agent: False`

## 12. Next Steps

1. ✅ Agent Spec created - **AWAITING USER APPROVAL**
2. Generate authoring bundle
3. Create Apex stubs: GetActiveMarketAlerts, GetImpactedClients
4. Create Prompt Template: Market_Advisory_Template
5. Create Flow: Market_Advisory_Dispatch_Flow
6. Write Agent Script code
7. Validate and preview
8. Deploy backing logic
9. Publish and activate