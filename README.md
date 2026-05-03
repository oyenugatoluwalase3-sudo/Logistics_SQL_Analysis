# Logistics Operations & Fleet Optimization Database

**Author:** Oyenuga Toluwalase  
**Role:** Data Analyst  
**Tech Stack:** SQL Server (T-SQL), Window Functions, CTEs, Relational Database Design

## Why I Built This
At the start of this project, my goal was simple: write SQL that works without throwing errors. 

But as I progressed, I realized SQL is less about writing code and more about understanding how real-world operations connect. I built this to model a real logistics system and answer practical business questions directly from raw data—from commercial agreements down to tracking a truck's maintenance downtime. 

## Data Architecture Flow
The database is structured to track shipments from contract to physical execution:
```text
[ Customers ] ──(Request)──> [ Loads ] ──(Assigned to)──> [ Trips ] ──(Generate)──> [ Delivery Events ]