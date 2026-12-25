module RuboCop
  module Cop
    module Dude
      class StepList < RuboCop::Cop::Base
        KEYWORDS = %i[Given When Then And But].freeze
        DSL = 'Cucumber::Glue::Dsl'.freeze
        LIST = 'Step %s is not in the list; ' \
               'only the list in .rubocop.yml counts.'
        LITERAL = 'Step pattern is not a literal; ' \
                  'only the list in .rubocop.yml counts.'
        TWICE = 'Step %s is defined twice in this file.'

        def on_new_investigation
          @seen = {}
        end

        def on_send(node)
          check_step(node) if step?(node)
        end

        private

        def step?(node)
          KEYWORDS.include?(node.method_name) && dsl_or_self?(node.receiver)
        end

        def dsl_or_self?(receiver)
          receiver.nil? || receiver.source == DSL
        end

        def check_step(node)
          pattern = pattern_of(node.first_argument)
          return add_offense(node, message: LITERAL) unless pattern

          message = problem(node, pattern)
          add_offense(node, message: message) if message
        end

        def problem(node, pattern)
          return format(TWICE, pattern) if repeated?(pattern)
          return if allowed?(node, pattern)

          format(LIST, pattern)
        end

        def repeated?(pattern)
          seen = @seen.key?(pattern)
          @seen[pattern] = true
          seen
        end

        def allowed?(node, pattern)
          file_ok? && steps.include?([node.method_name.to_s, pattern])
        end

        def file_ok?
          path = processed_source.file_path
          config.path_relative_to_config(path) == cop_config['File']
        end

        def steps
          cop_config['Steps'].map do |step|
            [step['keyword'], normal(step['pattern'])]
          end
        end

        def pattern_of(arg)
          return unless literal?(arg)

          normal(text_of(arg))
        end

        def literal?(arg)
          return false unless arg
          return true if arg.str_type?

          arg.regexp_type? && arg.children.all? { |child| plain?(child) }
        end

        def plain?(child)
          child.str_type? || child.regopt_type?
        end

        def text_of(arg)
          return arg.value if arg.str_type?

          arg.children.select(&:str_type?).map(&:value).join
        end

        def normal(text)
          text.gsub('\/', '/')
        end
      end
    end
  end
end
