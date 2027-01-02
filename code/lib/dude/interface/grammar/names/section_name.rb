require_relative '../../../env'
require_relative '../../filters'
require_relative '../../cli'
require_relative '../../../local/body'
require_relative '../../../dudes/parentage'
require_relative '../../../dudes/lists/known'
require_relative '../name'
require_relative '../../../refusal'
require_relative '../sentence'

module Dude
  module Interface
    module Grammar
      module Names
        class SectionName
          NAMED = Filters::NAMED
          DEFAULT = Name::DEFAULT
          Body = Local::Body
          Parentage = Dudes::Parentage
          MARK = Parentage::MARK
          Known = Dudes::Lists::Known

          VERBS = [*Body.words, 'plan']

          def initialize(args, registry)
            @words = args.flat_map(&:split) - ['cat']
            @registry = registry
          end

          def call
            return unless verb && name

            [NAMED, *name.split, verb, *id_words]
          end

          private

          def verb = @verb ||= (VERBS & [@words.first, @words.last]).first

          def name
            @name ||= group.empty? ? default : exact || last_part || live
          end

          def default = (self.class.default if dudes.any? || verb == 'plan')

          def self.default = (DEFAULT if Env.session.nil?)

          def group
            left = @words.dup
            left.delete_at(left.first == verb ? 0 : -1)
            left.shift(id_words.size)
            left.map { |word| word.sub(/\A@(?=.)/, '') }
          end

          def id_words
            return [] unless verb == 'plan' && @words.first == 'plan'

            @words.drop(1).take(1)
          end

          def exact
            [group.join(' '), group.join(MARK)]
              .find { |name| dudes.include?(name) }
          end

          def single? = group.size == 1 && !short_taken?

          def known = @known ||= Known.new(@registry)

          def live
            group.first if single? && known.dude?(group.first)
          end

          def last_part
            return unless single?

            found = ending_in(group.first)
            return found.first if found.size < 2

            names = found.join(', ')
            raise Refusal, "more than one dude named #{group.first}: #{names}"
          end

          def short_taken?
            @registry.doms.key?(group.first) ||
              Cli.all_commands.key?(group.first)
          end

          def ending_in(word) = Parentage.new(@registry.roster).answering(word)

          def dudes = @registry.roster.keys
        end
      end
    end
  end
end
