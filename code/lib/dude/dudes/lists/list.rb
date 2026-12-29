require_relative '../../loops/agents'
require_relative '../parentage'
require_relative '../../dom/assignment'
require_relative '../../dom/jobs/rank'
require_relative '../../dom/store'
require_relative '../../transcript/dude_registry'
require_relative '../../job/reader'
require_relative 'crew'
require_relative 'keep'
require_relative 'no_dom'
require_relative 'session_colors'

module Dude
  module Dudes
    def self.list(...) = Lists.list(...)
    def self.list_class = Lists.list_class

    module Lists
      def self.list(...) = List.new(...)
      def self.list_class = List

      class List
        include Dom
        Agents = Loops::Agents
        Reader = Job::Reader
        DudeRegistry = Transcript::DudeRegistry

        Rank = Dom::Jobs::Rank

        EVERY = Keep.new([])

        def initialize(
          agents = Agents.new,
          store = Store.new,
          registry = DudeRegistry.new.tap(&:load),
          jobs = Reader.new,
          struck: false, parentage: Parentage.method(:new),
          assignment: Assignment.method(:new)
        )
          @agents = agents
          @store = store
          @jobs = jobs
          @assignment = assignment
          @crew = Crew.new(registry, struck, parentage)
        end

        def call(type = nil, minus: [], **query)
          text(blocks(type, minus: minus, **query))
        end

        def blocks(type = nil, minus: [], **query)
          kept = subtract(of(type: type, **query), minus)
          doms, rows, placed = gather(kept)
          no_dom = NoDom.new(doms)
          pairs = roster_rows(nil, rows, kept) + live_pairs(placed, nil)
          no_dom.head(pairs) +
            dom_blocks(doms, rows, placed, kept) + no_dom.tail(pairs)
        end

        def counts
          doms, rows, placed = gather(EVERY)
          doms.to_h do |dom|
            [dom['name'], dom_lines(dom, rows, placed, EVERY).size]
          end
        end

        def dons(name = nil, minus: [])
          doms, rows, = gather(EVERY)
          @crew.dons.lines(doms, rows, @colors, name, subtract(EVERY, minus))
        end

        private

        def text(blocks)
          blocks.flat_map { |header, pairs| [*header, *pairs.map(&:last)] }
            .join("\n")
        end

        def subtract(kept, minus) =
          minus.reduce(kept) { |acc, group| acc.without(of(**group)) }

        def gather(kept)
          @colors = SessionColors.new(@jobs.call)
          doms = @store.load
          rows = @agents.rows('--all')
          @known = @crew.doms(doms)
          [doms, rows, unlisted(rows, kept, @assignment.call(doms))]
        end

        def unlisted(rows, kept, assignment)
          rows.select { |row| @crew.stranger?(rows, row) }
            .select { |row| kept.call(row['name'], assignment.dom_of(row)) }
            .group_by { |row| assignment.dom_of(row) }
        end

        def dom_blocks(doms, rows, placed, kept)
          dom_order(doms, placed, kept, rows).flat_map do |name|
            dom = @known.fetch(name)
            dom_block(dom, rows, placed, kept)
          end
        end

        def dom_order(doms, placed, kept, rows)
          rostered = @crew.rows(kept, rows, @known).keys
            .filter_map { |name| @crew.dom_of(name, @known) }
          names = doms.map { |d| d['name'] }
          Store.order(rostered | (names & placed.keys))
        end

        def dom_block(dom, rows, placed, kept)
          lines = dom_lines(dom, rows, placed, kept)
          header = Store.header(dom, dom['name'])
          lines.empty? ? [] : [[header, lines]]
        end

        def dom_lines(dom, rows, placed, kept)
          live = live_pairs(placed, dom['name'])
          (roster_rows(dom['name'], rows, kept) + live)
            .sort_by { |key, _| Rank.of(key, @crew.dons.don(dom)) }
        end

        def roster_rows(dom, rows, kept)
          mine = kept.with(@crew.predicates.of_dom(dom))
          @crew.rows(mine, rows, @known).map do |name, data|
            live = rows.find { |row| row['name'] == name }
            [name, @colors.roster_line(name, data, live)]
          end
        end

        def live_pairs(placed, name)
          placed.fetch(name, []).map { |row| [row['name'], live_line(row)] }
        end

        def live_line(row) = @colors.live(row)

        def of(**query) = Keep.new(@crew.predicates.call(**query))
      end
    end
  end
end
