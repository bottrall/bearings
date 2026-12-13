# frozen_string_literal: true

class Bearings::Site
  Group = Data.define(
    :label, #: String
    :pages, #: Array[Bearings::Site::Page]
    :extras #: Hash[String, untyped]
  )

  ASSIGNED_VERSION = /\bVERSION\s*=\s*['"]([^'"]+)['"]/ #: Regexp

  # @dynamic details
  attr_reader :details #: Bearings::Manifests::Site
  # @dynamic version
  attr_reader :version #: String?
  # @dynamic groups
  attr_reader :groups #: Array[Bearings::Site::Group]
  # @dynamic pages
  attr_reader :pages #: Array[Bearings::Site::Page]

  # @rbs details: Bearings::Manifests::Site
  # @rbs version: String?
  # @rbs groups: Array[Bearings::Site::Group]
  # @rbs pages: Array[Bearings::Site::Page]
  # @rbs return: void
  def initialize(details:, version:, groups:, pages:)
    @details = details
    @version = version
    @groups = groups
    @pages = pages
    freeze
  end

  class << self
    # @rbs manifest: Bearings::Manifests::Manifest
    # @rbs files: Hash[String, String]
    # @rbs markdown: Bearings::_Markdown
    # @rbs return: [Bearings::Site, Array[Bearings::Problem]]
    def build(manifest:, files:, markdown:)
      version = read_version(manifest.site.version, files)
      listed = manifest.groups.flat_map { |group| group.pages.map { |entry| [group.label, entry] } } #: Array[[String, Bearings::Manifests::Page]]
      entries = listed.map(&:last)
      numbers = chapter_numbers(entries.map(&:source))
      documents = entries.to_h { |entry| [entry.source, document(entry.source, files, markdown)] }
      found = documents.select { |_, document| document.is_a?(Bearings::Documents::Document) } #: Hash[String, Bearings::Documents::Document]
      kept = listed.select { |_, entry| found.key?(entry.source) }
      neighbours = adjacent(kept.map { |_, entry| entry.slug })
      pages = kept.map do |label, entry|
        page(
          entry,
          label,
          numbers.fetch(entry.source),
          manifest.site,
          found.fetch(entry.source),
          neighbours.fetch(entry.slug)
        )
      end
      problems = [version, *documents.values].grep(Bearings::Problem) #: Array[Bearings::Problem]
      site = new(
        details: manifest.site,
        version: (version if version.is_a?(String)),
        groups: groups(manifest.groups, pages),
        pages:
      )
      [site, problems]
    end

    private

    # @rbs path: String?
    # @rbs files: Hash[String, String]
    # @rbs return: String | Bearings::Problem | nil
    def read_version(path, files)
      return unless path

      files.fetch(path, '')[ASSIGNED_VERSION, 1] || Bearings::Problem.new(
        check: 'version',
        level: :error,
        file: path,
        line: 1,
        message: 'has no version',
        hint: "set VERSION = '…' in it, or point `site.version` at the file that does"
      )
    end

    # @rbs sources: Array[String]
    # @rbs return: Hash[String, String]
    def chapter_numbers(sources)
      sources.group_by { |source| File.dirname(source) }.values.flat_map do |folder|
        folder.map.with_index(1) { |source, number| [source, format('%02d', number)] }
      end.to_h
    end

    # @rbs source: String
    # @rbs files: Hash[String, String]
    # @rbs markdown: Bearings::_Markdown
    # @rbs return: Bearings::Documents::Document | Bearings::Problem
    def document(source, files, markdown)
      text = files.fetch(source, nil)
      text ? Bearings::Guide.parse(source, text, markdown) : missing(source)
    end

    # @rbs slugs: Array[String]
    # @rbs return: Hash[String, [String?, String?]]
    def adjacent(slugs)
      slugs.zip([nil, *slugs], slugs.drop(1)).to_h { |slug, previous, following| [slug, [previous, following]] }
    end

    # @rbs entry: Bearings::Manifests::Page
    # @rbs label: String
    # @rbs num: String
    # @rbs site: Bearings::Manifests::Site
    # @rbs document: Bearings::Documents::Document
    # @rbs neighbours: [String?, String?]
    # @rbs return: Bearings::Site::Page
    def page(entry, label, num, site, document, neighbours)
      previous_slug, next_slug = neighbours
      Bearings::Site::Page.new(
        title: document.title,
        slug: entry.slug,
        description: entry.description,
        group_label: label,
        featured: entry.featured,
        num:,
        url: "/guides/#{entry.slug}/",
        markdown_url: "/guides/#{entry.slug}.md",
        canonical_url: under(site.url, "guides/#{entry.slug}/"),
        source_path: entry.source,
        edit_url: under(site.repo, "edit/main/#{entry.source}"),
        previous_slug:,
        next_slug:,
        document:,
        extras: entry.extras
      )
    end

    # @rbs source: String
    # @rbs return: Bearings::Problem
    def missing(source)
      Bearings::Problem.new(
        check: 'source',
        level: :error,
        file: source,
        line: 1,
        message: 'is listed in the manifest but was not found',
        hint: 'add the file, or remove its page from the manifest'
      )
    end

    # @rbs base: String?
    # @rbs path: String
    # @rbs return: String?
    def under(base, path)
      "#{base.delete_suffix('/')}/#{path}" if base
    end

    # @rbs listed: Array[Bearings::Manifests::Group]
    # @rbs pages: Array[Bearings::Site::Page]
    # @rbs return: Array[Bearings::Site::Group]
    def groups(listed, pages)
      by_source = pages.to_h { |page| [page.source_path, page] }
      listed.map do |group|
        Bearings::Site::Group.new(
          label: group.label,
          pages: group.pages.filter_map { |entry| by_source[entry.source] },
          extras: group.extras
        )
      end
    end
  end
end
