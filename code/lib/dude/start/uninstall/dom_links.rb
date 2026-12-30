require_relative '../../env'
require_relative '../../files'
require_relative 'mover'
require_relative '../../files'

module Dude
  module Start
    class Uninstall
      class DomLinks
        Plan = Struct.new(:leaving, :moves, :notes)
        GONE = 'points to a gone dude home'.freeze
        NOT_MADE = 'not made by dude'.freeze
        STAYS = 'its dude stays'.freeze
        DUDES = 'its dudes stay'.freeze
        UNREAD = 'cannot read'.freeze

        def initialize(dom, folder, doms, rows, gone)
          @dom, @folder, @doms = dom, folder, doms
          @gone = rows.slice(*gone)
          @stayed = rows.except(*gone)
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
          partial = failed.size < plan.moves.size
          Files.rmdir(@dom) if partial && Files.empty?(@dom)
          [failed.map { |link, _| cannot(link) }, failed.map(&:last)]
        end

        private

        def unread?
          Files.directory?(@dom) &&
            !(Files.readable?(@dom) && Files.executable?(@dom))
        end

        def check(plan, name, row)
          count = plan.notes.size
          pairs(name, row).each { link_plan(plan, name, *_1) }
          plan.leaving << name if plan.notes.size == count && !staying?(name)
        end

        def link_plan(plan, name, link, text)
          path = source(link)
          return unless Files.exist?(path) || Files.symlink?(path)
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
          Files.symlink?(path) && Files.readlink(path) == text
        end

        def staying?(name)
          parent = field(@doms[name], 'parent')
          return true if @stayed.values.any? { of?(field(_1, 'dom'), name) }

          parent != '' && staying?(parent)
        end

        def of?(dom, name)
          dom == name || field(@doms[dom], 'parent') == name
        end

        def others
          names = @doms.flat_map { |name, row| pairs(name, row).map(&:first) }
          links.reject { names.include?(_1) }.filter_map { other(_1) }
        end

        def links
          return [] unless Files.directory?(@dom)

          Files.children(@dom).select { Files.symlink?(source(_1)) }
        end

        def other(link)
          path = source(link)
          target = where(Files.readlink(path), @dom)
          return note(path, STAYS) if home?(@stayed, target)
          return note(path, GONE) if home?(@gone, target)
        end

        def home?(rows, target)
          rows.values.any? { where(field(_1, 'home'), @dom) == target }
        end

        def where(text, base)
          return if text.empty?

          full = Env.expand(text, base)
          Files.real(full) ||
            File.join(real(File.dirname(full)), File.basename(full))
        end

        def real(path) = Files.real(path) || path

        def field(row, key) = row.is_a?(Hash) ? row[key].to_s : ''

        def shift(link) = Mover.move(source(link), target(link))

        def source(link) = File.join(@dom, link)

        def target(link) = File.join(@folder, 'dom', link)

        def cannot(link) = note(source(link), 'cannot move')

        def note(path, reason) = "#{path} (#{reason})"
      end
    end
  end
end
