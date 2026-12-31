IF EXISTS (SELECT 1 FROM analytics.fact_collision HAVING
    COUNT(*) <> 477732
 OR COUNT(DISTINCT collision_id) <> 477732
 OR SUM(persons_injured) <> 118418
 OR SUM(persons_killed) <> 506
 OR SUM(total_casualties) <> 118924
 OR SUM(is_fatal) <> 486
 OR SUM(has_casualties) <> 87255
 OR SUM(vulnerable_user_collision) <> 31438
 OR SUM(injury_count_mismatch) <> 8969
 OR SUM(fatality_count_mismatch) <> 10
 OR SUM(IIF(coordinate_status='Valid',1,0)) <> 356577
 OR SUM(IIF(coordinate_status='Missing',1,0)) <> 121132
 OR SUM(IIF(coordinate_status='Suspicious',1,0)) <> 23) THROW 51003,'Collision totals differ from the reference snapshot.',1;
IF (SELECT COUNT(*) FROM analytics.bridge_collision_factor)<>648011 THROW 51004,'Factor count mismatch.',1;
SELECT * FROM reporting.vw_executive_kpis;
