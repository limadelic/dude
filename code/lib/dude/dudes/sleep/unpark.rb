require_relative '../claude'
require_relative 'run/id'
require_relative 'parked'
require_relative '../resume_flags'
require_relative '../birth/transcript_file'

module Dude
  module Dudes
    module Sleep
      class Unpark
        def initialize(name, parked = Parked.new, folder = nil, registry = nil,
          transcripts = Birth::TranscriptFile)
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
          check_transcript(row['id'])
          Run::Id.launch(
            '--bg', *name(row), '--resume', row['id'],
            *flags(row),
            chdir: File.expand_path(@folder || row['cwd'])
          )
        end

        def registry = @registry ||= ResumeFlags.default_registry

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

        def check_transcript(id)
          return if @transcripts.new(id).exist?

          raise Claude::Failed, "no transcript #{id}"
        end
      end
    end
  end
end
