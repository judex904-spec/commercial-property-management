# Commercial Property Management

This project implements a comprehensive building operations platform for commercial property managers. The smart contract coordinates tenant services with lease tracking, maintenance workflows from request through completion, financial record keeping with categorization, and operational reporting with key performance metrics.

**Tenant Management**: Register tenants with unit assignments and lease periods, track service request history per tenant

**Maintenance Coordination**: Priority-based work orders (1-5 scale), optional vendor assignments, dual completion authority for property managers or assigned vendors

**Financial Operations**: Transaction recording with type classification, tenant linkage, and category tagging for expense analysis

**Reporting**: Generate operational snapshots including occupancy rates (0-100% validation), revenue/expense totals, and maintenance activity counts

Built with Clarity maps for each operational domain, leveraging optional types for vendor assignments and completion timestamps. The completion logic uses `or` to allow both property managers and assigned vendors to mark work complete, providing operational flexibility while maintaining access control.
