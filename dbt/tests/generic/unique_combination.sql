{#
  Fails if any combination of the given columns appears more than once.
  Used to check the grain of a model, e.g. one row per region per interval.
  Returns the duplicated combinations and how many times each appears.
#}
{% test unique_combination(model, columns) %}

select
    {{ columns | join(', ') }},
    count(*) as row_count
from {{ model }}
group by {{ columns | join(', ') }}
having count(*) > 1

{% endtest %}