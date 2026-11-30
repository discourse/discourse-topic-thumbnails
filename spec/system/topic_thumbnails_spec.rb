# frozen_string_literal: true

RSpec.describe "Topic Thumbnails" do
  fab!(:theme) { upload_theme_component }
  fab!(:topics) { Fabricate.times(5, :topic) }
  fab!(:user)

  before { sign_in user }

  {
    "grid" => "grid",
    "minimal-grid" => "minimal",
    "list" => "list",
    "blog-style" => "blog-style-grid",
  }.each do |style, class_name|
    it "renders topic thumbnails in #{style} style" do
      theme.update_setting(:default_thumbnail_mode, style)
      theme.save!

      visit "/latest"

      expect(page).to have_css(".topic-list.topic-thumbnails-#{class_name}")
      expect(page).to have_css(".topic-list-thumbnail", count: 5)
    end
  end

  it "renders topic thumbnails in masonry style" do
    theme.update_setting(:default_thumbnail_mode, "masonry")
    theme.save!

    visit "/latest"

    expect(page).to have_css(".topic-list.topic-thumbnails-masonry")
    expect(page).to have_css(".topic-list-thumbnail", count: 5)

    expect(page).to have_css(".topic-list-item.masonry-0")
  end

  context "with enable_outside_topic_lists" do
    fab!(:other_user, :user)
    fab!(:private_message) { Fabricate(:private_message_topic, user: other_user, recipient: user) }

    before do
      theme.update_setting(:enable_outside_topic_lists, true)
      theme.save!
    end

    it "does not render thumbnails on private message lists" do
      visit "/u/#{user.username}/messages"

      expect(page).to have_css(".topic-list-item", count: 1)
      expect(page).to have_no_css(".topic-list-thumbnail")
      expect(page).to have_no_css(".topic-list[class*='topic-thumbnails-']")
    end
  end
end
