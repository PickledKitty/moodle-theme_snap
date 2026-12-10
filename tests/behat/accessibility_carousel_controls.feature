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
# Tests for the front page carousel's controls: small slide dots, but big enough to tap; the bar sits across the
# slide's bottom edge, inside the carousel; the previous and next arrows stay white in dark mode.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The front page carousel's controls are easy to reach
  In order to pause the carousel or pick a slide, on a phone too
  As a user
  I need slide buttons at least 24 pixels square, and controls that don't cover the slide's text or the page below

  Background:
    Given the following config values are set as admin:
      | cover_carousel  | 1               | theme_snap |
      | slide_one_title | Slide one       | theme_snap |
      | slide_one_image | /slide-one.png  | theme_snap |
      | slide_two_title | Slide two       | theme_snap |
      | slide_two_image | /slide-two.png  | theme_snap |
    And the following config values are set as admin:
      | enablemyhome    | 1 |
      | defaulthomepage | 0 |

  @javascript @accessibility
  Scenario Outline: Each slide button is a 24 pixel square at <size>
    Given I change window size to "<size>"
    When I log in as "admin"
    And I am on site homepage
    Then the "width" style of "#snap-site-carousel .carousel-indicators button:not(.active)" should be "24px"
    And the "height" style of "#snap-site-carousel .carousel-indicators button:not(.active)" should be "24px"
    And the "#snap-site-carousel .carousel-controls-capsule" "css_element" should meet accessibility standards

    Examples:
      | size    |
      | 640x900 |
      | large   |

  @javascript @accessibility
  Scenario Outline: The controls sit across the slide's bottom edge, inside the carousel, at <size>
    Given I change window size to "<size>"
    When I log in as "admin"
    And I am on site homepage
    Then the middle of "#snap-site-carousel .carousel-controls-capsule" should be level with the bottom of "#snap-carousel-container .carousel-item.active"
    And "#snap-site-carousel .carousel-controls-capsule" should end above the bottom of "#snap-site-carousel"

    Examples:
      | size    |
      | 640x900 |
      | large   |

  @javascript @accessibility
  Scenario Outline: The previous and next arrows stay white on the black bar in <mode> mode
    Given the following config values are set as admin:
      | enablecolourmodes | 1 | theme_boost |
    And the following "user preferences" exist:
      | user  | preference             | value  |
      | admin | theme_boost_colourmode | <mode> |
    When I log in as "admin"
    And I am on site homepage
    Then the "data-bs-theme" attribute of "html" "css_element" should contain "<mode>"
    And the "filter" style of "#snap-site-carousel .carousel-control-prev" should be "none"
    And the "filter" style of "#snap-site-carousel .carousel-control-next" should be "none"
    And the "color" style of "#snap-site-carousel .carousel-control-prev" should be "rgb(255, 255, 255)"
    And the "#snap-site-carousel .carousel-controls-capsule" "css_element" should meet accessibility standards

    Examples:
      | mode  |
      | light |
      | dark  |
