require_relative 'refusal'
require_relative 'helpers/cli'
require_relative 'helpers/sentence_command'
require_relative 'helpers/switch_command'
require_relative 'helpers/usage'
require_relative 'dudes/aside'
require_relative 'dudes/claude/missing'

module Dude
  class Pick
    def initialize(words, registry)
      @words = words
      @registry = registry
    end

    def call
      return usage if refused?

      [nil, pairs]
    rescue Refusal, Dudes::Claude::Missing => e
      [e.message, []]
    end

    private

    def usage = [Helpers::Usage::TEXT, []]

    def refused? = Helpers::Cli.dashed?(@words) || command.refused?

    def command = @command ||= Helpers::SentenceCommand.new(checked, @registry)

    def pairs
      dudes = Helpers::SwitchCommand.new(
        command.words,
        @registry
      ).targets(takeover: false)
      renames = Dudes::Aside.plan(@registry, dudes.map(&:name)).to_h
      dudes.map { |dude| [renames.fetch(dude.name, dude.name), dude.id] }
    end

    def checked = Helpers::Cli.checked(@words, @registry)
  end
end
