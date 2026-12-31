require_relative 'patterns'

module DudeGrammar
  module ScenarioTags
    include Patterns

    def roster_of(tag)
      tag[ROSTER, 1]
    end

    def roster_for(scenario, needs_home)
      name = scenario.tags.map { |tag| roster_of(tag.name) }.compact.last
      name || (NO_ROSTER if needs_home)
    end

    def tag_mode(scenario)
      scenario.tags.map { |tag| tag.name[CLAUDE, 1] }.compact.last
    end

    def caller_of(scenario)
      scenario.tags.map { |tag| tag.name[DUDE, 1] }.compact.last
    end

    def minion_of(scenario) = scenario.tags.any? { _1.name == '@minion' }

    def gem_mode(scenario)
      mode = scenario.tags.map { |tag| tag.name[GEM, 1] }.compact.last
      mode || 'offline'
    end
  end
end
