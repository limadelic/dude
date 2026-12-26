require 'digest'

module RuboCop
  module Cop
    module Dude
      class FilesPerFolder < RuboCop::Cop::Base
        def on_new_investigation
          return if bad.empty?

          add_offense(processed_source.buffer.source_range, message: message)
        end

        def external_dependency_checksum
          Digest::SHA1.hexdigest(entries.join("\n"))
        end

        private

        def bad
          @bad ||= counted.reject { |_, count| fine?(count) }
        end

        def counted
          folders.map { |folder| [folder, files(folder)] }
        end

        def fine?(count)
          count.zero? || count.between?(min, max)
        end

        def message
          bad.map do |folder, count|
            "#{folder} has #{count} #{noun(count)}, #{min} to #{max} is right"
          end.join("\n")
        end

        def noun(count)
          count == 1 ? 'file' : 'files'
        end

        def folders
          subs = entries.select { |path| File.directory?(full(path)) }
          (roots + subs).reject { |folder| skipped?(folder) }
        end

        def skipped?(folder)
          skip.any? { |pattern| File.fnmatch(pattern, folder) }
        end

        def files(folder)
          entries.count do |path|
            File.dirname(path) == folder && wanted?(path)
          end
        end

        def wanted?(path)
          name = File.basename(path)
          File.file?(full(path)) &&
            patterns.any? { |pattern| File.fnmatch(pattern, name) }
        end

        def entries
          @entries ||= roots.flat_map do |root|
            Dir.glob('**/*', base: full(root)).map do |path|
              File.join(root, path)
            end
          end
        end

        def full(path)
          File.join(base, path)
        end

        def base
          File.dirname(config.loaded_path)
        end

        def roots
          cop_config['Roots']
        end

        def patterns
          cop_config['Files']
        end

        def skip
          cop_config['Skip']
        end

        def min
          cop_config['Min']
        end

        def max
          cop_config['Max']
        end
      end
    end
  end
end
