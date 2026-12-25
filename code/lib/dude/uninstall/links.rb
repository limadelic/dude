require_relative 'mover'
require_relative 'real_path'

module Dude
  class Uninstall
    class Links
      def initialize(dom, folder, homes)
        @dom = dom
        @folder = folder
        @homes = homes
        @links = scan
      end

      def run(gone, stayed)
        @links.filter_map do |name, (text, real)|
          check(name, text, real, gone, stayed)
        end
      end

      private

      def scan
        return {} unless Dir.exist?(@dom)

        Dir.children(@dom).select { File.symlink?(path(_1)) }
          .to_h { [_1, [File.readlink(path(_1)), RealPath.of(path(_1))]] }
      end

      def check(name, text, real, gone, stayed)
        return stays(name) if kept?(text, real, stayed)
        return move(name) if gone.include?(text.chomp('/'))
        return unless gone_real?(real, gone)

        "#{path(name)} (points to a gone dude home another way)"
      end

      def kept?(text, real, stayed)
        stayed.include?(text.chomp('/')) || stayed_real?(real, stayed)
      end

      def gone_real?(real, gone)
        !real.nil? && gone.any? { @homes[_1] == real }
      end

      def stayed_real?(real, stayed)
        !real.nil? && stayed.any? { @homes[_1] == real }
      end

      def stays(name) = "#{path(name)} (its dude stays)"

      def move(name)
        return if Mover.move(path(name), File.join(@folder, 'dom', name))

        "#{path(name)} (cannot move)"
      end

      def path(name) = File.join(@dom, name)
    end
  end
end
