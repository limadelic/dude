module Dude
  module Dudes
    class PubFinder
      class SymlinkRegistry
        def find_name_for_target(target)
          return nil unless Dir.exist?(::Dude::GLOBAL_DIR)

          Dir.children(::Dude::GLOBAL_DIR).find { |n| matches?(n, target) }
        end

        private

        def matches?(name, target)
          link = File.join(::Dude::GLOBAL_DIR, name)
          return false unless File.symlink?(link)

          File.readlink(link).chomp('/') == target.chomp('/')
        end
      end
    end
  end
end
