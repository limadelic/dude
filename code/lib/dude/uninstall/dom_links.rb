require_relative 'mover'
require_relative 'real_path'

module Dude
  class Uninstall
    class DomLinks
      Plan = Struct.new(:leaving, :moves, :notes)
      GONE = 'points to a gone dude home'.freeze
      NOT_MADE = 'not made by dude'.freeze
      STAYS = 'its dude stays'.freeze
      DUDES = 'its dudes stay'.freeze
      UNREAD = 'cannot read'.freeze

      def initialize(dom, folder, doms, rows, gone)
        @dom = dom
        @folder = folder
        @doms = doms
        @gone = rows.slice(*gone)
        @stayed = rows.except(*gone)
      end

      def sweep(roster, gone)
        plan = self.plan
        stop = roster.stop(gone, plan.leaving)
        return plan.notes + stop if stop

        notes, failed = move(plan)
        plan.notes + notes + roster.run(gone, plan.leaving - failed)
      end

      def plan
        plan = Plan.new([], [], [])
        return plan.tap { _1.notes << note(@dom, UNREAD) } if unread?

        @doms.each { |name, row| check(plan, name, row) }
        plan.notes.concat(others)
        plan
      end

      def move(plan)
        failed = plan.moves.reject { |link, _| shift(link) }
        Dir.rmdir(@dom) if failed.size < plan.moves.size && Dir.empty?(@dom)
        [failed.map { |link, _| cannot(link) }, failed.map(&:last)]
      end

      private

      def unread?
        Dir.exist?(@dom) && !(File.readable?(@dom) && File.executable?(@dom))
      end

      def check(plan, name, row)
        count = plan.notes.size
        pairs(name, row).each { link_plan(plan, name, *_1) }
        plan.leaving << name if plan.notes.size == count && !staying?(name)
      end

      def link_plan(plan, name, link, text)
        path = source(link)
        return unless File.exist?(path) || File.symlink?(path)
        return plan.notes << note(path, NOT_MADE) unless made?(path, text)
        return plan.notes << note(path, DUDES) if staying?(name)

        plan.moves << [link, name]
      end

      def pairs(name, row)
        parent = row['parent']
        own = [name, row['path']] unless parent
        [own, [label(row), parent || name]].compact.reject do |link, text|
          link.empty? || text.to_s.empty?
        end
      end

      def label(row) = File.basename(row['label'].to_s)

      def made?(path, text)
        File.symlink?(path) && File.readlink(path) == text
      end

      def staying?(name)
        @stayed.values.any? { of?(field(_1, 'dom'), name) }
      end

      def of?(dom, name)
        dom == name || field(@doms[dom], 'parent') == name
      end

      def others
        names = @doms.flat_map { |name, row| pairs(name, row).map(&:first) }
        links.reject { names.include?(_1) }.filter_map { other(_1) }
      end

      def links
        return [] unless Dir.exist?(@dom)

        Dir.children(@dom).select { File.symlink?(source(_1)) }
      end

      def other(link)
        path = source(link)
        target = where(File.readlink(path), @dom)
        return note(path, STAYS) if home?(@stayed, target)
        return note(path, GONE) if home?(@gone, target)
      end

      def home?(rows, target)
        rows.values.any? { where(field(_1, 'home'), @dom) == target }
      end

      def where(text, base)
        return if text.empty?

        full = File.expand_path(text, base)
        RealPath.of(full) ||
          File.join(real(File.dirname(full)), File.basename(full))
      end

      def real(path) = RealPath.of(path) || path

      def field(row, key) = row.is_a?(Hash) ? row[key].to_s : ''

      def shift(link) = Mover.move(source(link), target(link))

      def source(link) = File.join(@dom, link)

      def target(link) = File.join(@folder, 'dom', link)

      def cannot(link) = note(source(link), 'cannot move')

      def note(path, reason) = "#{path} (#{reason})"
    end
  end
end
