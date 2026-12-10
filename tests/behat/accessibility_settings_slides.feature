# This file is part of Moodle - http://moodle.org/
#
# Moodle is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Moodle is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Moodle.  If not, see <http://www.gnu.org/licenses/>.
#
# Tests for the carousel slides' settings on Snap's Cover display settings: grouped by slide under headings, side
# by side on wide screens and one after another on narrow ones; what they share is said once, above them.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The carousel slides' settings are grouped by slide
  In order to set up each carousel slide, on a phone too
  As an admin
  I need each slide's settings together under its own heading, with room to read them

  @javascript @accessibility
  Scenario: On a wide screen the slides sit side by side, each under its heading
    Given I change window size to "large"
    And I log in as "admin"
    And I visit "/admin/settings.php?section=themesettingsnap"
    When I click on "Cover display" "link"
    Then "Slide 1" "heading" should exist
    And "Slide 2" "heading" should exist
    And "Slide 3" "heading" should exist
    And the top of "#admin-slide_two_heading" should be level with the top of "#admin-slide_one_heading"
    And the top of "#admin-slide_three_title" should be level with the top of "#admin-slide_one_title"
    # What the slides share is said once, above them, not under each slide.
    And I should see "Slide images can be .gif, .jpg, .png, .svg, .webp files."
    And I should see "Each slide can also have an image for small screens"
    And "#admin-slide_one_image .form-filetypes-descriptions" "css_element" should not be visible
    And "#admin-slide_two_image_small .form-filetypes-descriptions" "css_element" should not be visible
    And I should not see "Each slide can also have an image" in the "#admin-slide_three_image_small" "css_element"
    And the "#themesnapcoverdisplay" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: On a narrow screen the slides come one after another, and their settings still save
    Given I change window size to "640x900"
    And I log in as "admin"
    And I visit "/admin/settings.php?section=themesettingsnap"
    When I click on "Cover display" "link"
    Then "#admin-slide_one_subtitle" should be above "#admin-slide_two_heading"
    And "#admin-slide_two_subtitle" should be above "#admin-slide_three_heading"
    And the right edge of "#admin-slide_one_image" should be inside the window
    And the "#themesnapcoverdisplay" "css_element" should meet accessibility standards
    And I set the field "s_theme_snap_slide_two_title" to "Second slide"
    And I press "Save changes"
    And I click on "Cover display" "link"
    And the field "s_theme_snap_slide_two_title" matches value "Second slide"
