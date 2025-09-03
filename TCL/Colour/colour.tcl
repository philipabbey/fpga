#####################################################################################
#
#  Distributed under MIT Licence
#    See https://github.com/philipabbey/fpga/blob/main/LICENCE.
#
#####################################################################################
#
# TCL script to colour clocked primitives by clock source for visualisation.
#
# Usage:
#   source -notrace {colour.tcl}
#
# Reference:
#   http://blog.abbey1.org.uk/index.php/technology/visualising-clock-domain-crossings-in-vivado
#
#####################################################################################

# Remove all highlighted colourings and marks for a blank canvas.
#
proc uncolor_registers {} {
    unhighlight_objects -quiet [get_highlighted_objects]
    unmark_objects -quiet [get_marked_objects]
}
 
# Colourise just the currently selected objects, and mark the ASYNC_REG registers.
#
# Returns a list of primitive instance names with multiple clocks that could
# not be highlighted multiple times.
#
proc colour_selected_primitives_by_clock_source {{objs {}}} {
  if {[llength $objs] == 0} {
    set objs [get_selected_objects]
  }
  if {[llength $objs] == 0} {
    error "No cells selected or passed as a parameter."
  }
  uncolor_registers
  set nextcol 1
  set unhighlightable {}
  foreach o $objs {
    set clks [get_clocks -of_objects $o -quiet]
    if {[llength $clks] == 1} {
      if {![info exists clksrcarr($clks)]} {
        if {$nextcol >=  21} {
          error "Run out of colours"
        }
        # Add a new clock & color
        set clksrcarr($clks) $nextcol
        puts "Colour Index = $clksrcarr($clks), Clock = $clks"
        set clkport [get_port $clks -quiet]
        if {[llength $clkport] > 0} {
          highlight_objects -color_index $clksrcarr($clks) $clkport
          highlight_objects -color_index $clksrcarr($clks) [get_nets -segments [get_property SOURCE_PINS $clks]]
        }
        # Deal with differential clocks
        set clkport [get_ports $clks -quiet]
        if {[llength $clkport] > 0} {
          set dp [get_property DIFF_PAIR_PORT $clkport -quiet]
          if {([llength $dp] > 0) && (![info exists clksrcarr($dp)])} {
            # Make the differential clock the same as its pair.
            set clksrcarr($dp) $clksrcarr($clks)
            puts "Colour Index = $clksrcarr($dp), Clock = $dp (differential clock)"
            set diffport [get_port $dp -quiet]
            if {[llength $diffport] > 0} {
              highlight_objects -color_index $clksrcarr($dp) $diffport
              # Need to find a way to grab the net here
              highlight_objects -color_index $clksrcarr($clks) [get_nets -segments $diffport]
            }
          }
        }
        incr nextcol
        if {$nextcol == 2 || $nextcol == 5} {
          # Skip these colours (yellow and blue)
          incr nextcol
        }
      }
      # Highlight primitives and clock nets
      if {([get_property IS_PRIMITIVE $o] == 1)              ||
          ([get_property TYPE         $o] == "GLOBAL_CLOCK") ||
          ([get_property TYPE         $o] == "LOCAL_CLOCK")  ||
          ([get_property TYPE         $o] == "SIGNAL")} {
        highlight_objects -color_index $clksrcarr($clks) $o
      }
      # Identify synchronising registers
      if {[get_property ASYNC_REG $o] == 1} {
        # RGB for Black
        mark_objects -rgb {0 0 0} $o
      }
    } else {
      # Ignore pins when listing unhighlightable objects
      if {[llength [get_pins {vp891_fmc300_i/test_clk/frequency_counter_0/U0/frequency_counter_regs_inst/AR[0]} -quiet]] == 0} {
        lappend unhighlightable $o
        puts "Unhighlightable $o"
      }
    }
  }
  return $unhighlightable
}
