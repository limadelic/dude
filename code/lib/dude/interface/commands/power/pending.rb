require_relative '../../../dudes/birth/start_folder'
require_relative '../../target/selection'

module Dude
  module Interface
    module Commands
      module Power
        class Pending
          Selection = Interface::Target::Selection
          StartFolder = Dudes::Birth::StartFolder

          def initialize(words, retired, caller_id)
            @words = words
            @retired = retired
            @caller_id = caller_id
          end

          def call
            ordered(names.map { |name| [name, @retired.roster[name]] })
              .map { |name, row| [name, row['id'], folder(name)] }
          end

          private

          def names
            Selection.new(words_for, @retired).dude_names(every: true)
          end

          def words_for
            @words.map { |word| aside_name(word) || word }
          end

          def aside_name(word)
            return if @retired.roster.key?(word)

            @retired.roster.select { |_, row| row['was'] == word }.keys.last
          end

          def folder(name)
            dom = @retired.parentage.dom(name)
            StartFolder.of(name, dom, @retired)
          end

          def ordered(pairs)
            mine, others = pairs.partition do |_name, row|
              row['id'] == @caller_id
            end
            others + mine
          end
        end
      end
    end
  end
end
