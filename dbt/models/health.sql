-- One row per source (legacy or collected since phase 3): volume, freshness, salary coverage, last run outcome.
with last_run as (
    select source_id, debut, statut from {{ legacy('core/run') }}
    qualify row_number() over (partition by source_id order by debut desc) = 1
), p as (select source_id, max(last_seen) as last_seen from {{ ref('postings') }} group by 1)
select
    source_id,
    coalesce(s.etat_collecte, 'collecting') as collect_state,
    r.offers,
    r.offers_with_salary,
    r.salary_pct,
    r.rank as salary_rank,
    greatest(max(os.vue_derniere_fois), max(p.last_seen)) as last_seen,
    count(*) filter (where os.etat = 'quarantaine') as quarantined,
    coalesce(max(l.debut), max(p.last_seen)) as last_run_at,
    l.statut as last_run_status
from {{ legacy('core/source') }} s
full join p using (source_id)
left join {{ ref('source_ranking') }} r using (source_id)
left join {{ legacy('core/offre_source') }} os using (source_id)
left join last_run l using (source_id)
group by all
