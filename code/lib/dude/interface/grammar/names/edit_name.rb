require_relative 'section_name'
require_relative '../../../local/body'

module Dude
  module Interface
    module Grammar
      module Names
        class EditName
          Body = Local::Body
          EDITS = %w[rm set].freeze

          def self.edit?(command, verb)
            EDITS.include?(verb) && Body.words.include?(command)
          end

          def initialize(args, registry)
            @args = args
            @registry = registry
          end

          def call
            return unless self.class.edit?(@args[1], @args[2])

            named = SectionName.new(@args.take(2), @registry).call
            named && [*named, *@args.drop(2)]
          end
        end
      end
    end
  end
end
