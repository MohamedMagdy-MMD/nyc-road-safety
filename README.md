# New York City road safety

**Mohamed Magdy** · SQL Server · Power BI · DAX

**New York recorded fewer collisions but more injuries in January and February 2017 than in the same months of 2016.**

[![New York City road safety · Overview](previews/overview.png)](previews/overview.png)

## Key insights

- From January 2015 through February 2017, 87,255 of 477,732 recorded collisions involved casualties.
- The records count 118,418 people injured and 506 fatalities. One collision can affect several people.

## Business impact

Prioritize locations where high collision frequency coincides with severe outcomes. Compare like months and obtain traffic exposure before estimating risk per journey.

## Dataset & resources

[Find matching data on Kaggle](https://www.kaggle.com/datasets/nypd/vehicle-collisions) · [Power BI layout](power-bi/report-pbir.zip)

Use `database.csv` and filter to January 2015 through February 2017. Reconcile 477,732 collisions before counting people injured or killed.

Select **Download** on Kaggle. Sign-in may be required. This listing is a reference for reproduction. The exact original download version is unconfirmed.

---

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

[View Mohamed Magdy’s portfolio](https://github.com/MohamedMagdy-MMD)
