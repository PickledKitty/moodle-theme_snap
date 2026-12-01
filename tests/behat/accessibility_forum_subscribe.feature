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
# Tests for the forum's Subscribe to forum switch in Snap.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The forum's Subscribe to forum switch sits beside its label
  In order to read what the switch does
  As a student
  I need the Subscribe to forum switch beside its label, not on top of it

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | 1        | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | format |
      | Course 1 | C1        | topics |
    And the following "course enrolments" exist:
      | user     | course | role    |
      | student1 | C1     | student |
    And the following "activities" exist:
      | activity | name       | intro        | course | idnumber |
      | forum    | Test forum | A test forum | C1     | forum1   |

  @javascript @accessibility
  Scenario: The switch doesn't cover its label, and works
    Given I change window size to "large"
    And I log in as "student1"
    When I am on the "Test forum" "forum activity" page
    Then I should see "Subscribe to forum"
    And the element "label[for^='forum-subscription-toggle']" should not be covered by "[data-type='forum-subscription-toggle']"
    And I click on "Subscribe to forum" "checkbox"
    And I wait until the page is ready
    And the field "Subscribe to forum" matches value "1"
    And the page should meet accessibility standards
