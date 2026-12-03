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
# Tests for Change card image, the course cards' own image.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: A course's card image, apart from its cover image
  In order to have course cards that look right at their size
  As a teacher
  I need to give the cards their own image, cropped to their shape, and keep the wide cover image for the course page

  Background:
    Given the following "courses" exist:
      | fullname | shortname | format |
      | Course 1 | C1        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the course "C1" has the cover image "bpd_bikes_1280px.jpg"

  @javascript @accessibility
  Scenario: A teacher crops the cover image to a card image with the keyboard, then goes back to the cover image
    Given I change window size to "large"
    And I log in as "teacher1"
    And I am on "Course 1" course homepage
    When I click on "Change card image" "button"
    Then I should see "The cards show the cover image." in the "Change card image" "dialogue"
    And "Use the cover image instead" "button" should not exist in the "Change card image" "dialogue"
    And the page should meet accessibility standards
    And I click on "Crop the cover image" "button" in the "Change card image" "dialogue"
    And ".cropper-container" "css_element" should exist in the "Change card image" "dialogue"
    And I press the tab key
    And the focused element is ".snap-card-image-cropbox" "css_element"
    And I press the down key
    And I click on "Save" "button" in the "Change card image" "dialogue"
    And I should see "Card image saved. Course cards show it now."
    And the focused element is "Change card image" "button"
    # The card image now, and the cover image stays.
    And I wait until "Change card image" "dialogue" does not exist
    And I click on "Change card image" "button"
    And I should see "Current card image" in the "Change card image" "dialogue"
    And I click on "Use the cover image instead" "button" in the "Change card image" "dialogue"
    And I should see "Card image removed. Course cards show the cover image."
    And the focused element is "Change card image" "button"
    And I wait until "Change card image" "dialogue" does not exist
    And I click on "Change card image" "button"
    And I should see "The cards show the cover image." in the "Change card image" "dialogue"
    # Escape closes it, and focus goes back to the button.
    And I press the escape key
    And I wait until "Change card image" "dialogue" does not exist
    And the focused element is "Change card image" "button"

  @javascript
  Scenario: Students can't change the card image
    Given I log in as "student1"
    When I am on "Course 1" course homepage
    Then "Change card image" "button" should not exist
