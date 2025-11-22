class Article < ApplicationRecord
  belongs_to :category
  before_save :normalize_line_endings

  extend FriendlyId
  friendly_id :title, use: [:slugged, :finders]

  validates_presence_of :title, :slug
  validates_uniqueness_of :slug

  default_scope { order(created_at: :desc) }

  before_validation(on: :create) do
    self.slug = self.title.parameterize if self.slug.empty?
  end

  def intro_text
    content.split("\n\n", 2)[0]
  end

  def has_only_intro?
    content.split("\n\n").length <= 1
  end

  def self.only_visible
    Article.where(visible: true)
  end

  #== Footer ==
  def self.footer_title
    "Footer"
  end

  def self.footer_article
    Article.find_by(title: Article.footer_title)
  end

  #== About Us ==
  # TODO: Set correct title
  def self.about_us_title
    "Footer"
  end

  def self.about_us_article
    Article.find_by(title: Article.about_us_title)
  end

  #== Contacts ==
  # TODO: Set correct title
  def self.contacts_title
    "Footer"
  end

  def self.contacts_article
    Article.find_by(title: Article.contacts_title)
  end

  protected

  def normalize_line_endings
    self.content = self.content.gsub /\r\n?/, "\n"
  end
end
