require_relative 'local/body'
require_relative 'name'
require_relative 'refusal'
require_relative 'sentence'

module Dude
  class SectionName
    VERBS = Local::Body::HEADINGS.keys

    def initialize(args, registry)
      @words = args.flat_map(&:split) - ['cat']
      @registry = registry
    end

    def call
      return unless verb && name

      [Sentence::NAMED, *name.split, verb]
    end

    private

    def verb = @verb ||= (VERBS & [@words.first, @words.last]).first

    def name = @name ||= group.empty? ? default : exact || last_part

    def default = (Name::DEFAULT if ENV['CLAUDE_CODE_SESSION_ID'].nil?)

    def group
      left = @words.dup
      left.delete_at(left.first == verb ? 0 : -1)
      left.map { |word| word.sub(/\A@(?=.)/, '') }
    end

    def exact
      [group.join(' '), group.join(' ⑂ ')].find { |name| dudes.include?(name) }
    end

    def last_part
      return if group.size > 1 || @registry.doms.key?(group.first)

      found = ending_in(group.first)
      return found.first if found.size < 2

      names = found.join(', ')
      raise Refusal, "more than one dude named #{group.first}: #{names}"
    end

    def ending_in(word)
      dudes.select { |name| name.end_with?(".#{word}", "⑂ #{word}") }
    end

    def dudes = @registry.roster.keys
  end
end
