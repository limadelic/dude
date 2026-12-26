require_relative 'refusal'
require_relative 'helpers/cli'
require_relative 'helpers/sentence_command'
require_relative 'helpers/switch_command'
require_relative 'dudes/aside'

module Dude
  class Pick
    def initialize(words, registry)
      @words = words
      @registry = registry
    end

    def call
      [nil, pairs]
    rescue Refusal => e
      [e.message, []]
    end

    private

    def pairs
      words = Helpers::SentenceCommand.new(checked, @registry).words
      renames = Dudes::Aside.plan(@registry, words).to_h
      Helpers::SwitchCommand.new(words, @registry).targets(takeover: false)
        .map { |dude| [renames.fetch(dude.name, dude.name), dude.id] }
    end

    def checked = Helpers::Cli.checked(@words, @registry)
  end
end
