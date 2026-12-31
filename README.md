# New York City road safety

**Mohamed Magdy** · SQL Server · Power BI · DAX

New York City recorded fewer crashes in January and February 2017 than in the same months of 2016, yet more people were injured. This analysis compares crash frequency with injury severity.

## Project files

- [dax/measures.dax](<dax/measures.dax>)
- [sql/01_import.sql](<sql/01_import.sql>)
- [sql/02_build.sql](<sql/02_build.sql>)
- [sql/03_views.sql](<sql/03_views.sql>)
- [sql/04_validate.sql](<sql/04_validate.sql>)
- [sql/05_analysis.sql](<sql/05_analysis.sql>)

## Working with the code

The SQL scripts target SQL Server. Review schema names and input requirements in a separate development database before running any setup scripts. DAX definitions and checks depend on matching tables and relationships in Power BI.

This public edition contains selected analysis code. Source records, local connections, imported report files and query outputs are excluded. The scripts require the corresponding dataset and model to run.

## Power BI report layout

[Download the PBIR report definition](power-bi/report-pbir.zip) · 3 report pages · 369 visual definitions

This archive contains the report layout and field bindings. It excludes the semantic model, imported data, external images and custom branding. To render the visuals in Power BI Desktop, extract the archive and place a compatible model in a sibling folder named `nyc-road-safety.SemanticModel`. Open `definition.pbir` inside the report folder. The layout alone cannot display live values.
