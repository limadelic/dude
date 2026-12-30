require_relative '../../env'
require_relative '../../claude/cli'
require_relative 'run/id'
require_relative 'parked'
require_relative 'run/resume_flags'
require_relative '../../claude/transcript/record'

module Dude
  module Dudes
    module Sleep
      class Unpark
        ResumeFlags = Run::ResumeFlags
        Record = Claude::Transcript::Record
        Id = Run::Id
        Named = Claude::Failure::Named

        def initialize(name, parked = Parked.new, folder = nil, registry = nil,
          transcripts = Record)
          @name = name
          @parked = parked
          @folder = folder
          @registry = registry
          @transcripts = transcripts
        end

        def call
          row = @parked.read[@name]
          return unless row

          resume(row)
        end

        def flags(row)
          saved = row.fetch('flags', [])
          return saved if flag?(row, '--settings')
          return saved + ResumeFlags.settings(@name, registry) if kept?(row)

          ResumeFlags.flags(@name, registry, row['id'])
        end

        private

        def resume(row)
          verify(row['id'])
          Id.launch(
            '--bg', *name(row), '--resume', row['id'],
            *flags(row),
            chdir: Env.expand(@folder || row['cwd'])
          )
        end

        def registry = @registry ||= ResumeFlags.loaded

        def name(row)
          return [] if flag?(row, '--name')

          ['--name', @name]
        end

        def kept?(row) = row.key?('flags')

        def flag?(row, flag)
          row.fetch('flags', []).any? do |word|
            word == flag || word.start_with?("#{flag}=")
          end
        end

        def verify(id)
          return if @transcripts.new(id).exist?

          raise Named, "#{@name} has no session to bring back"
        end
      end
    end
  end
end
