;;; web_live_corpus.l — live-fetched simple.wikipedia.org summaries (Maru https-open).
;;; sorted by title; pages: (title provenance (list (list atom sentence template) ...))
(define WEB-LIVE-CORPUS (list
  (list "Acid" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Acid 443 4456 32 1797654339 3 3"
        (list
          (list (l-atom 'in (list "acid" "compound")) "An acid is a type of chemical compound" "copula")
          (list (l-atom 'type (list "acid")) "An acid is a type of chemical compound" "copula")
          (list (l-atom 'have (list "acid" "changed")) "The definition of an acid has changed as people discovered more about chemistry" "have")
        ))
  (list "Air" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Air 443 4062 32 1797654340 1 0"
        (list
          
        ))
  (list "Atom" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Atom 443 4737 32 1797654342 6 4"
        (list
          (list (l-atom 'in (list "atom" "matter")) "An atom is an extremely small piece of matter" "copula")
          (list (l-atom 'piece (list "atom")) "An atom is an extremely small piece of matter" "copula")
          (list (l-atom 'in (list "mass" "atoms")) "All normal matter – everything that has mass – is made of atoms" "copula")
          (list (l-atom 'in (list "thought" "matter")) "The atom cannot be broken to parts by chemistry, so people once thought it was the smallest piece of matter that could exist" "copula")
          (list (l-atom 'piece (list "thought")) "The atom cannot be broken to parts by chemistry, so people once thought it was the smallest piece of matter that could exist" "copula")
        ))
  (list "Carbon" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Carbon 443 4413 32 1797654344 4 2"
        (list
          (list (l-atom 'in (list "carbon" "c")) "Carbon is a very important chemical element, with a chemical symbol of C" "copula")
          (list (l-atom 'element (list "carbon")) "Carbon is a very important chemical element, with a chemical symbol of C" "copula")
        ))
  (list "Cell" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Cell 443 4374 32 1797654345 3 3"
        (list
          (list (l-atom 'in (list "cell" "organisms")) "In biology, the cell is the basic structure of organisms" "copula")
          (list (l-atom 'structure (list "cell")) "In biology, the cell is the basic structure of organisms" "copula")
          (list (l-atom 'in (list "things" "cells")) "All living things are made up of cells, from the organs in the human body to the parts of plants" "copula")
          (list (l-atom 'up (list "things")) "All living things are made up of cells, from the organs in the human body to the parts of plants" "copula")
          (list (l-atom 'in (list "cells" "cells")) "All cells are made by the division of cells that already exist" "copula")
        ))
  (list "Cloud" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Cloud 443 4204 32 1797654348 1 1"
        (list
          (list (l-atom 'in (list "cloud" "sky")) "A cloud is water vapour in the atmosphere (sky) that has condensed into very small water droplets or ice crystals that appear in visible shapes or formations above the ground" "copula")
        ))
  (list "Earth" "fetch-fail Earth"
        (list
          
        ))
  (list "Electricity" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Electricity 443 4502 32 1797654357 3 3"
        (list
          (list (l-atom 'in (list "electricity" "current")) "Electricity is the presence and flow of electric current" "copula")
          (list (l-atom 'presence (list "electricity")) "Electricity is the presence and flow of electric current" "copula")
          (list (l-atom 'can (list "electricity" "transfer" "energy")) "Using electricity, we can transfer energy in ways that make machines work" "can")
          (list (l-atom 'in (list "form" "conductors")) "Its best-known form is the flow of electrons through conductors such as copper wires" "copula")
        ))
  (list "Energy" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Energy 443 4635 32 1797654360 9 4"
        (list
          
        ))
  (list "Fish" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Fish 443 4450 32 1797654361 4 1"
        (list
          (list (l-atom 'in (list "fish" "animals")) "Fish are a group of animals which live in water and respire from their gills" "copula")
        ))
  (list "Force" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Force 443 5016 32 1797654364 8 5"
        (list
          
        ))
  (list "Gas" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Gas 443 5491 32 1797654365 8 7"
        (list
          (list (l-atom 'in (list "gas" "forms")) "A gas is one of the main forms, or states, of matter, like solids, liquids, and plasmas" "copula")
          (list (l-atom 'shape (list "special")) "What makes gases special is that they do not have a fixed shape or a set volume" "copula")
          (list (l-atom 'have (list "instead" "lot")) "Instead, gas particles, tiny atoms or molecules, are spread out, move freely, and have a lot of energy" "have")
          (list (l-atom 'apart (list "particles")) "Because the particles are so far apart and do not stick to each other much, gases can spread out to fill any space or container they are in" "copula")
          (list (l-atom 'compression (list "spaces")) "Gases can also be squeezed into smaller spaces, which is called compression" "copula")
          (list (l-atom 'in (list "gases" "science")) "Gases are really important in science" "copula")
          (list (l-atom 'important (list "gases")) "Gases are really important in science" "copula")
          (list (l-atom 'in (list "gases" "nature")) "Gases are all around us, from the air we breathe to the fuel in engines, and they play big roles in nature and technology" "copula")
        ))
  (list "Gravity" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Gravity 443 4265 32 1797654367 3 1"
        (list
          
        ))
  (list "Heat" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Heat 443 4381 32 1797654369 2 2"
        (list
          (list (l-atom 'in (list "heat" "energy")) "Heat, or thermal energy, is the sum of the kinetic energy of atoms or molecules" "copula")
          (list (l-atom 'sum (list "heat")) "Heat, or thermal energy, is the sum of the kinetic energy of atoms or molecules" "copula")
          (list (l-atom 'in (list "energy" "temperature")) "In thermodynamics, heat means energy which is moved between two things when one of them has a higher temperature than the other" "copula")
        ))
  (list "Hydrogen" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Hydrogen 443 4885 32 1797654371 7 3"
        (list
          (list (l-atom 'in (list "hydrogen" "universe")) "Hydrogen is the lightest and most abundant element in the universe" "copula")
          (list (l-atom 'lightest (list "hydrogen")) "Hydrogen is the lightest and most abundant element in the universe" "copula")
          (list (l-atom 'have (list "hydrogen" "weight")) "Hydrogen also has a standard atomic weight of 1.008" "have")
          (list (l-atom 'in (list "hydrogen" "temperature")) "Hydrogen is a colorless, odorless, and tasteless gas at room temperature" "copula")
        ))
  (list "Ice" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Ice 443 4457 32 1797654373 4 3"
        (list
          (list (l-atom 'name (list "ice")) "Ice is the common name for frozen water" "copula")
          (list (l-atom 'cold (list "ice")) "Liquid water becomes solid ice when it is very cold" "copula")
        ))
  (list "Iron" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Iron 443 4515 32 1797654375 4 3"
        (list
          (list (l-atom 'element (list "iron")) "Iron is a chemical element and a metal" "copula")
          (list (l-atom 'in (list "core" "crust")) "It makes up much of the Earth's core, and is the fourth most common element in the Earth's crust" "copula")
          (list (l-atom 'fourth (list "core")) "It makes up much of the Earth's core, and is the fourth most common element in the Earth's crust" "copula")
        ))
  (list "Light" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Light 443 4507 32 1797654377 3 2"
        (list
          (list (l-atom 'in (list "light" "radiation")) "Light is a form of electromagnetic radiation" "copula")
          (list (l-atom 'form (list "light")) "Light is a form of electromagnetic radiation" "copula")
          (list (l-atom 'in (list "light" "darkness")) "Light is the opposite of darkness" "copula")
        ))
  (list "Liquid" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Liquid 443 4191 32 1797654378 3 2"
        (list
          (list (l-atom 'in (list "liquid" "matter")) "A liquid is a form of matter" "copula")
          (list (l-atom 'form (list "liquid")) "A liquid is a form of matter" "copula")
        ))
  (list "Magnet" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Magnet 443 4803 32 1797654380 4 3"
        (list
          (list (l-atom 'in (list "magnet" "metals")) "A magnet is an object made of magnetic metals such as iron, nickel, or cobalt, and sometimes certain rare earth metals like neodymium" "copula")
          (list (l-atom 'object (list "magnet")) "A magnet is an object made of magnetic metals such as iron, nickel, or cobalt, and sometimes certain rare earth metals like neodymium" "copula")
          (list (l-atom 'in (list "poles" "other")) "If the two poles are the same, the magnet and the other object will push away, or repel, from each other" "copula")
          (list (l-atom 'same (list "poles")) "If the two poles are the same, the magnet and the other object will push away, or repel, from each other" "copula")
        ))
  (list "Moon" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Moon 443 4120 32 1797654382 2 1"
        (list
          
        ))
  (list "Ocean" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Ocean 443 5214 32 1797654384 8 3"
        (list
          (list (l-atom 'in (list "ocean" "continents")) "An ocean is a large body of water between continents" "copula")
          (list (l-atom 'body (list "ocean")) "An ocean is a large body of water between continents" "copula")
          (list (l-atom 'big (list "oceans")) "Oceans are extremely big and they join smaller seas together" "copula")
        ))
  (list "Plant" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Plant 443 4434 32 1797654386 4 1"
        (list
          
        ))
  (list "Rain" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Rain 443 4263 32 1797654387 3 2"
        (list
          (list (l-atom 'in (list "rain" "precipitation")) "Rain is a kind of precipitation" "copula")
          (list (l-atom 'kind (list "rain")) "Rain is a kind of precipitation" "copula")
          (list (l-atom 'in (list "precipitation" "water")) "Precipitation is any kind of water that falls from clouds in the sky, like rain, hail, sleet and snow" "copula")
        ))
  (list "River" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/River 443 4717 32 1797654389 4 2"
        (list
          (list (l-atom 'in (list "river" "water")) "A river is a stream of water that flows through a channel on the surface of the ground" "copula")
          (list (l-atom 'stream (list "river")) "A river is a stream of water that flows through a channel on the surface of the ground" "copula")
          (list (l-atom 'in (list "flows" "side")) "The passage where the river flows is called the riverbed and the earth on each side is called a riverbank" "copula")
        ))
  (list "Salt" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Salt 443 4318 32 1797654391 2 2"
        (list
          (list (l-atom 'in (list "salt" "attached")) "In chemistry, a salt is any neutral chemical compound made of cations attached to anions" "copula")
          (list (l-atom 'compound (list "salt")) "In chemistry, a salt is any neutral chemical compound made of cations attached to anions" "copula")
          (list (l-atom 'in (list "salt" "food")) "The most common example of a salt is sodium chloride, with the chemical formula NaCl - this is the table salt that people use in food" "copula")
        ))
  (list "Snow" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Snow 443 4478 32 1797654393 4 1"
        (list
          (list (l-atom 'in (list "snow" "ice")) "Snow is a form of ice" "copula")
        ))
  (list "Solid" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Solid 443 4542 32 1797654395 4 3"
        (list
          (list (l-atom 'in (list "solid" "states")) "Solid is one of the four common states of matter" "copula")
          (list (l-atom 'together (list "solids")) "The molecules in solids are closely bound together, so they can only vibrate" "copula")
        ))
  (list "Sound" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Sound 443 4400 32 1797654397 8 2"
        (list
          (list (l-atom 'in (list "sound" "pressure")) "Sound is caused by waves of pressure called sound waves" "copula")
          (list (l-atom 'caused (list "sound")) "Sound is caused by waves of pressure called sound waves" "copula")
          (list (l-atom 'in (list "sounds" "molecules")) "All sounds are made by vibrations of molecules" "copula")
        ))
  (list "Star" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Star 443 4454 32 1797654399 3 3"
        (list
          (list (l-atom 'in (list "star" "bright")) "A star is a very large ball of bright, glowing, hot matter in space called plasma, which are held together by gravity" "copula")
          (list (l-atom 'ball (list "star")) "A star is a very large ball of bright, glowing, hot matter in space called plasma, which are held together by gravity" "copula")
          (list (l-atom 'hot (list "because")) "They emit light because they are very hot" "copula")
          (list (l-atom 'in (list "sun" "star")) "The Sun is an example of a star that is at the center of the solar system" "copula")
        ))
  (list "Sun" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Sun 443 4570 32 1797654400 5 1"
        (list
          (list (l-atom 'in (list "sun" "center")) "The Sun, also known as Sol, was a star at the center of the solar system" "copula")
        ))
  (list "Water" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Water 443 4968 32 1797654402 8 2"
        (list
          (list (l-atom 'in (list "water" "atoms")) "Water is a simple chemical compound made of two hydrogen atoms and one oxygen atom" "copula")
          (list (l-atom 'compound (list "water")) "Water is a simple chemical compound made of two hydrogen atoms and one oxygen atom" "copula")
        ))
  (list "Wind" "open simple.wikipedia.org 1734780640 /api/rest_v1/page/summary/Wind 443 4411 32 1797654404 4 4"
        (list
          (list (l-atom 'in (list "wind" "gases")) "Wind is the flow of gases" "copula")
          (list (l-atom 'flow (list "wind")) "Wind is the flow of gases" "copula")
          (list (l-atom 'in (list "wind" "air")) "On Earth, wind is mostly the movement of air" "copula")
          (list (l-atom 'mostly (list "wind")) "On Earth, wind is mostly the movement of air" "copula")
          (list (l-atom 'in (list "wind" "gases")) "In outer space, solar wind is the movement of gases or particles from the sun through space" "copula")
          (list (l-atom 'movement (list "wind")) "In outer space, solar wind is the movement of gases or particles from the sun through space" "copula")
        ))
))
