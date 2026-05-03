public with sharing class GetImpactedClients {
    
    public class Request {
        @InvocableVariable(label='Sector' description='Filter by affected sector (optional)')
        public String sector;
        
        @InvocableVariable(label='Severity Threshold' description='Minimum impact severity: High, Medium, or Low (optional)')
        public String severityThreshold;
    }
    
    public class Result {
        @InvocableVariable(label='Clients' description='List of impacted clients')
        public List<ClientInfo> clients;
        
        public Result() {
            this.clients = new List<ClientInfo>();
        }
    }
    
    public class ClientInfo {
        @InvocableVariable(label='Client Name' description='Name of the client')
        public String clientName;
        
        @InvocableVariable(label='Total AUM' description='Total assets under management')
        public Decimal totalAUM;
        
        @InvocableVariable(label='Risk Profile' description='Client risk profile')
        public String riskProfile;
        
        @InvocableVariable(label='Preferred Channel' description='Preferred communication channel')
        public String preferredChannel;
        
        @InvocableVariable(label='Impact Severity' description='Impact severity level')
        public String impactSeverity;
        
        @InvocableVariable(label='IT Sector Exposure %' description='IT sector exposure percentage')
        public Decimal itSectorExposurePct;
        
        public ClientInfo(String name, Decimal aum, String risk, String channel, String severity, Decimal itExposure) {
            this.clientName = name;
            this.totalAUM = aum;
            this.riskProfile = risk;
            this.preferredChannel = channel;
            this.impactSeverity = severity;
            this.itSectorExposurePct = itExposure;
        }
    }
    
    @InvocableMethod(
        label='Get Impacted Clients'
        description='Identifies clients impacted by market events based on their holdings and exposure'
    )
    public static List<Result> getImpactedClients(List<Request> requests) {
        List<Result> results = new List<Result>();
        
        if (requests == null || requests.isEmpty()) {
            Result emptyResult = new Result();
            results.add(emptyResult);
            return results;
        }
        
        Request req = requests[0];
        String sector = req.sector;
        String severityThreshold = req.severityThreshold;
        
        // Build dynamic SOQL query
        String query = 'SELECT Id, Name, Total_AUM__c, Risk_Profile__c, Preferred_Channel__c, ' +
                      'Impact_Severity__c, IT_Sector_Exposure_Pct__c ' +
                      'FROM Contact ' +
                      'WHERE Id IN (SELECT FinancialAccount__r.PrimaryOwner__c ' +
                      'FROM FinancialHolding__c ' +
                      'WHERE Market_Impact_Flag__c = true';
        
        // Add sector filter if provided
        if (String.isNotBlank(sector)) {
            query += ' AND Sector__c = :sector';
        }
        
        query += ')';
        
        // Add severity threshold filter if provided
        if (String.isNotBlank(severityThreshold)) {
            if (severityThreshold == 'High') {
                query += ' AND Impact_Severity__c = \'High\'';
            } else if (severityThreshold == 'Medium') {
                query += ' AND (Impact_Severity__c = \'High\' OR Impact_Severity__c = \'Medium\')';
            }
            // For 'Low' or any other value, include all severities
        }
        
        query += ' ORDER BY Total_AUM__c DESC NULLS LAST';
        
        // Execute query with field-level security
        List<Contact> impactedContacts = Database.query(query);
        
        Result result = new Result();
        
        for (Contact c : impactedContacts) {
            ClientInfo clientInfo = new ClientInfo(
                c.Name,
                c.Total_AUM__c != null ? c.Total_AUM__c : 0,
                c.Risk_Profile__c,
                c.Preferred_Channel__c,
                c.Impact_Severity__c,
                c.IT_Sector_Exposure_Pct__c != null ? c.IT_Sector_Exposure_Pct__c : 0
            );
            result.clients.add(clientInfo);
        }
        
        results.add(result);
        return results;
    }
}