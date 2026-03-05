class SkillSearchService
  attr_reader :query, :filters

  def initialize(query: nil, sort: 'newest', highlighted_only: false, safe_only: true)
    @query = query
    @sort = sort
    @highlighted_only = highlighted_only
    @safe_only = safe_only
  end

  def call
    scope = Skill.public_skills.hub_active

    # Apply text search
    scope = scope.search_by_text(@query) if @query.present?

    # Apply filters
    scope = scope.highlighted if @highlighted_only
    scope = scope.where(safety_status: %w[harmless pending]) if @safe_only

    # Apply sorting with ranking
    scope = apply_sorting(scope)

    scope
  end

  private

  def apply_sorting(scope)
    case @sort
    when 'newest'
      scope.by_newest
    when 'updated'
      scope.by_updated
    when 'downloads'
      scope.by_downloads
    when 'trending'
      # Join with latest trending snapshots
      scope.joins(:skill_trending_snapshots)
           .merge(SkillTrendingSnapshot.latest)
           .order('skill_trending_snapshots.rank ASC')
    else
      # Default: relevance ranking for text search
      if @query.present?
        scope.select("skills.*, ts_rank(search_vector, plainto_tsquery('simple', ?)) + (download_count / 100.0) AS rank_score", @query)
             .order('rank_score DESC')
      else
        scope.by_newest
      end
    end
  end
end
