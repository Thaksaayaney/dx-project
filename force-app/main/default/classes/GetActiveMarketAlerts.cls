public class GetActiveMarketAlerts {
    
    public class Result {
        @InvocableVariable(
            label='Alerts'
            description='List of active market alerts'
        )
        public List<AlertInfo> alerts;
    }
    
    public class AlertInfo {
        @InvocableVariable(
            label='Index Name'
            description='Name of the index affected'
        )
        public String indexName;
        
        @InvocableVariable(
            label='Change Percentage'
            description='Percentage change in the index'
        )
        public Decimal changePct;
        
        @InvocableVariable(
            label='Severity'
            description='Severity level of the alert'
        )
        public String severity;
        
        @InvocableVariable(
            label='Affected Sector'
            description='Sector affected by the market movement'
        )
        public String affectedSector;
        
        @InvocableVariable(
            label='Event Time'
            description='When the market event occurred'
        )
        public DateTime eventTime;
        
        @InvocableVariable(
            label='Impacted Client Count'
            description='Number of clients impacted'
        )
        public Integer impactedClientCount;
    }
    
    @InvocableMethod(
        label='Get Active Market Alerts'
        description='Retrieves active market alerts from Market_Alert__c object'
    )
    public static List<Result> getActiveAlerts() {
        Result result = new Result();
        result.alerts = new List<AlertInfo>();
        
        // Query active market alerts with field-level security
        List<Market_Alert__c> marketAlerts = [
            SELECT Id, Name, Index_Name__c, Change_Pct__c, Severity__c, 
                   Affected_Sector__c, Event_Time__c, Impacted_Client_Count__c
            FROM Market_Alert__c
            WHERE Is_Active__c = true
            ORDER BY Event_Time__c DESC
            LIMIT 100
        ];
        
        // Transform to AlertInfo objects
        for (Market_Alert__c alert : marketAlerts) {
            AlertInfo info = new AlertInfo();
            info.indexName = alert.Index_Name__c;
            info.changePct = alert.Change_Pct__c;
            info.severity = alert.Severity__c;
            info.affectedSector = alert.Affected_Sector__c;
            info.eventTime = alert.Event_Time__c;
            info.impactedClientCount = alert.Impacted_Client_Count__c != null ? 
                                       alert.Impacted_Client_Count__c.intValue() : 0;
            result.alerts.add(info);
        }
        
        return new List<Result>{ result };
    }
}