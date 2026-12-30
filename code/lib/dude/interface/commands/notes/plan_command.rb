require_relative 'section_command'
require_relative '../../../local/plan_file'
require_relative '../../../helpers/usage'
require_relative '../../../env'
require_relative '../../grammar/names/section_name'
require_relative '../../../terminal'
require_relative '../../../files'
require_relative '../../grammar/sentence'

module Dude
  module Interface
    module Commands
      module Notes
        class PlanCommand < SectionCommand
          Grammar = Interface::Grammar
          PlanFile = Local::PlanFile
          include Helpers::Usage
          include Grammar
          include Grammar::Names

          def self.shapes = [[/./], []]

          def call
            return usage unless plan_id

            found = owners.to_h { [_1, PlanFile.new(_1, plan_id).path] }.compact
            Terminal.abort "no plan named #{plan_id}" if found.empty?
            found.each { |owner, file| show(owner, file) }
          end

          private

          def plan_id = Sentence.new(@words).words.first

          def show(owner, file)
            return fail_file(file) unless Files.file?(file)

            Terminal.print "#{heading(owner)}\n" unless alone?
            Terminal.print Files.binread(file)
          end

          def fail_file(file)
            message = "no file at #{Env.tilde(file)}"
            alone? ? Terminal.abort(message) : Terminal.puts(message)
          end

          def alone? = owners.size == 1

          def owners
            @owners ||=
              bare? ? [SectionName.default || caller_name] : names
          end
        end
      end
    end
  end
end
