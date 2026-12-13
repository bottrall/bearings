# frozen_string_literal: true

class Bearings::Site::Page
  # @dynamic title
  attr_reader :title #: String
  # @dynamic slug
  attr_reader :slug #: String
  # @dynamic description
  attr_reader :description #: String?
  # @dynamic group_label
  attr_reader :group_label #: String
  # @dynamic featured
  attr_reader :featured #: bool
  # @dynamic num
  attr_reader :num #: String
  # @dynamic url
  attr_reader :url #: String
  # @dynamic markdown_url
  attr_reader :markdown_url #: String
  # @dynamic canonical_url
  attr_reader :canonical_url #: String?
  # @dynamic source_path
  attr_reader :source_path #: String
  # @dynamic edit_url
  attr_reader :edit_url #: String?
  # @dynamic previous_slug
  attr_reader :previous_slug #: String?
  # @dynamic next_slug
  attr_reader :next_slug #: String?
  # @dynamic document
  attr_reader :document #: Bearings::Documents::Document
  # @dynamic extras
  attr_reader :extras #: Hash[String, untyped]

  # @rbs title: String
  # @rbs slug: String
  # @rbs description: String?
  # @rbs group_label: String
  # @rbs featured: bool
  # @rbs num: String
  # @rbs url: String
  # @rbs markdown_url: String
  # @rbs canonical_url: String?
  # @rbs source_path: String
  # @rbs edit_url: String?
  # @rbs previous_slug: String?
  # @rbs next_slug: String?
  # @rbs document: Bearings::Documents::Document
  # @rbs extras: Hash[String, untyped]
  # @rbs return: void
  def initialize(
    title:,
    slug:,
    description:,
    group_label:,
    featured:,
    num:,
    url:,
    markdown_url:,
    canonical_url:,
    source_path:,
    edit_url:,
    previous_slug:,
    next_slug:,
    document:,
    extras:
  )
    @title = title
    @slug = slug
    @description = description
    @group_label = group_label
    @featured = featured
    @num = num
    @url = url
    @markdown_url = markdown_url
    @canonical_url = canonical_url
    @source_path = source_path
    @edit_url = edit_url
    @previous_slug = previous_slug
    @next_slug = next_slug
    @document = document
    @extras = extras
    freeze
  end

  # @rbs return: bool
  def diagrams?
    document.diagrams.any?
  end
end
