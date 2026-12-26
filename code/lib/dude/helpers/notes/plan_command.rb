require_relative 'section_command'
require_relative '../usage'
require_relative '../../homes'
require_relative '../../grammar/section_name'

module Dude
  module Helpers
    module Notes
      class PlanCommand < SectionCommand
        include Usage

        SHAPES = [[/./], []]

        def call
          return usage unless plan_id

          found = owners.to_h { [_1, plan_file(_1)] }.compact
          abort "failed: no plan named #{plan_id}" if found.empty?
          found.each { |owner, file| show(owner, file) }
        end

        private

        def plan_id = Dude::Grammar::Sentence.new(@words).words.first

        def plan_file(owner)
          line = plans(owner).find { _1.start_with?("- #{plan_id}: ") }
          line && File.expand_path(path_of(line), local_folder(owner))
        end

        def path_of(line)
          line.delete_prefix("- #{plan_id}: ").rpartition(', ').last.strip
        end

        def local_folder(owner) = File.dirname(Local::Resolver.path_of(owner))

        def plans(owner)
          Local::Body.new(Local::Resolver.path_of(owner), 'plans').lines
        end

        def show(owner, file)
          return fail_file(file) unless File.file?(file)

          print "#{heading(owner)}\n" unless alone?
          print File.binread(file)
        end

        def fail_file(file)
          message = "failed: no file at #{Homes.tilde(file)}"
          alone? ? abort(message) : puts(message)
        end

        def alone? = owners.size == 1

        def owners
          @owners ||=
            bare? ? [Grammar::SectionName.default || caller_name] : names
        end
      end
    end
  end
end
