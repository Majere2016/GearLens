// Original miniatures for the offline preview. Inline SVG IDs must remain unique
// when several items in a list use the same icon.
let gearLensIconIndex = 0;
function gearIcon(id) {
  const prefix = "gl-icon-" + (++gearLensIconIndex) + "-";
  const colors = {
    staff:    ["#ffeeff", "#d689ff", "#9042f7", "#3a087a"],
    amulet:   ["#edfff3", "#55ffb7", "#02be8f", "#035355"],
    ring:     ["#ecfdff", "#72eaff", "#1689ff", "#21228e"],
    cloak:    ["#ddfaff", "#5fb6ff", "#3c5adb", "#261257"],
    trinket:  ["#fff6dc", "#ffac61", "#f63535", "#760d36"],
    sword:    ["#eeffff", "#8cfff6", "#11adc6", "#103877"],
    helm:     ["#fff3d9", "#ffb552", "#fd6437", "#670f35"],
    robe:     ["#ffe6ed", "#ff799d", "#c22164", "#550933"],
    boots:    ["#f3ffff", "#6dd8ff", "#327bb5", "#202753"],
    belt:     ["#fff5c6", "#ffcf61", "#ee823c", "#652030"],
    bracer:   ["#e4fff5", "#5ceec7", "#339baf", "#213269"],
    bow:      ["#ffffcf", "#d2fd65", "#42c561", "#064939"],
    shoulder: ["#fff5ff", "#db91ff", "#984afa", "#381475"]
  };
  const [ice, glow, tint, ink] = colors[id] || colors.trinket;
  const url = name => "url(#" + prefix + name + ")";
  function ramp(name, stops, radial = false) {
    const tag = radial ? "radialGradient" : "linearGradient";
    const pos = radial ? 'cx="44%" cy="38%" r="67%"' : 'x2="38%" y2="100%"';
    return '<'+tag+' id="'+prefix+name+'" '+pos+'>' +
      stops.map((c,i) => '<stop offset="'+(i/(stops.length-1))+'" stop-color="'+c+'"/>').join("") +
      '</'+tag+'>';
  }
  const gold = url("g"), silver = url("s"), enamel = url("e"), jewel = url("j");
  const outline = "#0b0819", brown = "#602930", shadow = "#100b27", light = "#fffbc7";
  function path(d, fill, stroke = "none", width = 1) {
    return '<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+width+'"/>';
  }
  const line = (d, col, width) => path(d, "none", col, width);
  const shape = (d, fill) => path(d, fill, outline, 1.6);
  const both = content => content+'<g transform="translate(48) scale(-1 1)">'+content+'</g>';
  const dot = (cx, cy, r, color) => '<circle cx="'+cx+'" cy="'+cy+'" r="'+r+'" fill="'+color+'"/>';
  const sparkle = (x,y,size) => '<g transform="translate('+x+' '+y+') scale('+size+')">' +
    path("M-6 0L-1 -1L0 -7L1 -1L6 0L1 1L0 7L-1 1Z", "#fff") + '</g>';
  // Brilliant-cut stone with a pale edge, colored crown and dark pavilion.
  const gem = (x,y,w,h) => '<g transform="translate('+x+' '+y+') scale('+w/16+' '+h/20+')">' +
    path("M0 -10L8 -3L6 5L0 10L-6 5L-8 -3Z", enamel, shadow, 1.4) +
    path("M0 -10L-3 -3H-8Z", ice) +
    path("M0 -10L8 -3H3Z", glow) +
    path("M-8 -3H-3L0 10L-6 5Z", tint) +
    path("M3 -3H8L6 5L0 10Z", ink) +
    path("M-3 -3H3L0 10Z", glow) +
    path("M-3 -3L0 -10L3 -3Z", "#fff") +
    line("M-6 5L0 10L6 5", glow, 1.2) + '</g>';

  let art;
  switch (id) {
    case "staff":
      art = line("M0 49L30 15", outline, 6.7) +
        line("M0 49L30 15", brown, 5) +
        line("M-1 48L29 14", "#ffce74", 2.2) +
        line("M6 39L10 42M10 35L14 38M14 31L18 34", light, 1.6) +
        shape("M12 27L18 22L11 16L19 17Q15 7 25 3Q19 12 27 18Q35 26 45 17Q43 29 32 29L34 36L26 30L22 36Z", gold) +
        path("M18 22L26 25L22 30L14 27Z", brown) +
        line("M13 17L21 20Q31 32 42 23M15 27L22 34", light, 1.5) +
        shape("M19 18L29 7L43 4L40 17L30 27L21 25Z", gold) +
        '<g transform="rotate(43 32 15)">' + gem(32,15,16,26) + '</g>' +
        path("M18 15Q22 23 35 24L28 29L22 27Z", gold, brown, 1.1) +
        line("M19 17L24 22L34 24", light, 1.5) + sparkle(34,8,1.05) + sparkle(10,24,.5);
      break;
    case "amulet":
      art = both(line("M3 -2Q6 15 24 23", outline, 5) +
        line("M3 -2Q6 15 24 23", "#ad672e", 3.6) +
        '<path d="M3 -2Q6 15 24 23" fill="none" stroke="#fff2a3" stroke-width="2.2" stroke-dasharray="2 3"/>') +
        both(shape("M24 26L5 15L7 23L14 26L7 25L12 31L18 33L15 37L24 41Z", gold) +
          line("M6 17L15 24M10 27L18 31", light, 1.35)) +
        shape("M24 8L29 16L37 23L33 35L24 46L15 35L11 23L19 16Z",gold) +
        path("M24 15L35 24L31 34L24 41L17 34L13 24Z", brown) +
        gem(24,27,19,25) + dot(24,12,2,light) + sparkle(19,20,.84);
      break;
    case "ring":
      art = '<g transform="rotate(31 24 25)">' +
        '<ellipse cx="24" cy="27" rx="13.7" ry="16" fill="none" stroke="'+outline+'" stroke-width="10"/>' +
        '<ellipse cx="24" cy="27" rx="13.7" ry="16" fill="none" stroke="'+gold+'" stroke-width="7.6"/>' +
        line("M31 36Q37 28 31 19M17 18Q10 25 16 36",brown,2) +
        line("M8 28Q8 36 16 42M30 43Q38 38 40 29",light,1.55) +
        both(shape("M13 27L6 15L7 8L17 11L18 21Z",gold)+dot(11,16,2.2,tint)+dot(11,15,1,ice)) +
        shape("M9 8L18 2H30L39 8L34 16L24 23L14 16Z",gold) +
        gem(24,11.5,22,16) + '</g>' +
        sparkle(32,7,1.05) + sparkle(8,32,.62);
      break;
    case "cloak":
      art = shape("M18 14L33 9Q42 14 40 24Q39 32 46 39Q37 43 30 41L16 46L4 41L10 36L2 37Q16 27 18 14Z",enamel) +
        path("M23 18Q16 34 4 38L11 37L5 41L14 42Q23 37 23 18M31 19Q36 31 25 42L37 40Q33 39 31 19",ink) +
        path("M27 19Q27 36 15 43L20 43Q31 36 27 19M35 17Q36 32 43 39L39 38Z",glow) +
        line("M6 41L16 45L30 40L38 41L44 39",gold,2.15) +
        shape("M12 18Q11 6 24 3Q33 2 36 8L38 16L29 21Z",enamel) +
        path("M15 17Q17 9 24 9Q30 9 32 18L26 22Z",shadow,glow,1.2) +
        line("M13 17Q20 27 38 15",gold,2.5) +
        dot(26,21,4,brown) + dot(26,21,3,light) + dot(26,21,1.9,tint) + sparkle(27,20,.6);
      break;
    case "trinket":
      art = shape("M24 1L32 12L44 8L40 21L45 29L36 33L31 42L24 46L17 42L12 33L3 29L8 21L4 8L16 12Z",gold) +
        path("M7 12L19 17L24 5L30 17L41 12L36 21L42 28L34 31L24 43L14 31L6 28L12 21Z",brown) +
        dot(24,24,15.5,outline) + dot(24,24,14,gold) + dot(24,24,12.1,jewel) +
        path("M12 22Q13 11 26 13Q19 14 12 22",ice) +
        line("M8 31Q21 34 39 17M16 36Q32 39 39 28",gold,2.1) +
        line("M10 31Q23 32 38 18",light,.8) + sparkle(18,17,.85);
      break;
    case "sword":
      art = line("M6 43L20 29",outline,7) + line("M6 43L20 29",brown,4.5) +
        line("M7 38L11 42M10 35L14 39M13 32L17 36",light,1.3) +
        shape("M2 39L7 38L11 42L9 47L4 46Z",gold) +
        shape("M11 27L33 5L46 2L43 16L21 38Z",silver) +
        path("M12 27L34 6L45 3L18 32Z",ice) +
        path("M18 32L45 3L41 14L21 35Z",ink) +
        path("M22 30L44 5L41 16L27 29L31 20Z",glow) +
        line("M14 26L34 6L44 4", "#fff",1.4) +
        shape("M3 14L11 21L19 23L16 27L22 33L27 30L28 38L36 46L24 42L15 33L6 25Z",gold) +
        line("M5 18L10 23L18 25M26 35L30 42",light,1.4) +
        gem(16,32,11,12) + sparkle(36,8,.8);
      break;
    case "helm":
      art = shape("M6 25L10 13L24 6L38 13L42 25L37 38L24 46L11 38Z",silver) +
        path("M8 25L24 21L40 25L33 35L24 42L15 35Z",shadow) +
        both(shape("M14 23Q5 21 4 3L11 11L18 14Z",gold) +
          path("M9 23L22 27L20 30L12 27Z",glow) +
          path("M9 26L11 36L20 42L16 32Z",silver,outline,1.2) +
          line("M10 23L21 21",light,1.5)) +
        shape("M24 1L32 13L27 24L27 35L24 41L21 35L21 24L16 13Z",gold) +
        line("M24 22V37",light,1.5) + gem(24,14,10,16) + sparkle(20,11,.6);
      break;
    case "robe":
      art = shape("M15 4L24 10L33 4L44 12L46 26L37 29L32 19L31 25L39 43L24 47L9 43L17 25L16 19L11 29L2 26L4 12Z",enamel) +
        both(path("M8 12L16 14L17 25L11 42L18 43L24 25L17 8L14 6Z",ink) +
          line("M4 23L12 26M4 12L14 5L24 18M17 27L12 42L24 45",gold,2.1) +
          line("M19 27L16 41",glow,1.1)) +
        shape("M15 20L24 23L33 20L32 26L24 30L16 26Z",gold) +
        path("M24 28L28 42L24 44L20 42Z",gold) + gem(24,24,10,12) + sparkle(21,22,.6);
      break;
    case "boots":
      art = shape("M17 3L41 7L36 27L40 36L37 43L27 42L23 39Q7 47 2 38Q2 33 13 29L19 23Z",enamel) +
        path("M29 11L38 10L34 27L37 36L21 34L15 40L4 39L20 31Z",ink) +
        shape("M14 3L43 6L39 15L26 18L16 12Z",silver) +
        path("M17 6L40 9L27 14L19 11Z",tint) +
        shape("M3 36Q12 35 15 28L20 33L17 39L30 35L39 35L37 43L27 42L23 39L10 44L3 41Z",gold) +
        line("M18 18L36 23M16 25L34 30",gold,2.4) + gem(25,22,10,15) + sparkle(20,8,.6);
      break;
    case "bracer":
      art = '<g transform="rotate(31 24 24)">' +
        shape("M7 6L24 2L41 6L36 38L24 45L12 38Z",enamel) +
        path("M14 9L23 15L24 41L16 36Z",ink) +
        shape("M7 6L24 2L41 6L40 14L24 19L8 14Z",gold) +
        path("M10 7L24 4L38 7L24 11Z",shadow) +
        shape("M11 31L24 37L37 31L36 39L24 45L12 39Z",gold) +
        both(path("M9 14L22 23L24 39L17 29Z",silver,outline,1.1)) +
        gem(24,24,14,21) + '</g>' + sparkle(19,16,.75);
      break;
    case "belt":
      art = '<g transform="rotate(-19 24 24)">' +
        shape("M3 15Q24 1 45 15V32Q24 46 3 32Z",brown) +
        path("M7 16Q24 8 41 16Q24 23 7 16Z",shadow) +
        line("M4 16Q24 25 44 16M4 31Q24 41 44 31", gold,2.4) +
        both(dot(9,26,2.5,gold)) +
        shape("M12 19L24 11L36 19L35 34L24 42L13 34Z",gold) +
        path("M15 21L24 15L33 21L32 32L24 38L16 32Z",ink) +
        gem(24,26,14,20) + '</g>' + sparkle(20,20,.8);
      break;
    case "bow":
      art = line("M4 8L40 44",ice,1.4) +
        shape("M2 3L12 9Q19 3 28 10L37 12L39 21Q45 29 39 36L46 46L37 42L33 34Q38 25 29 19Q22 10 14 15L6 11Z",gold) +
        path("M7 7L12 11Q24 5 35 14Q43 24 37 35L42 42L36 37Q38 25 31 17Q21 8 13 13Z",ink) +
        line("M8 41L41 8",outline,4.6) + line("M8 41L41 8",gold,2.5) +
        shape("M27 12L45 3L37 22L35 13Z",silver) +
        path("M29 12L45 3L35 13Z",glow) +
        shape("M2 37L15 32L12 45L9 40L3 43Z",enamel) +
        gem(25,23,8,9) + sparkle(37,9,.7);
      break;
    case "shoulder":
      art = shape("M5 25L12 13L29 9L40 16L46 36L37 42L27 38L19 44L8 37Z",enamel) +
        path("M6 29L23 26L34 19L44 33L36 39L25 34L18 41L9 36Z",ink) +
        line("M8 32L18 39L27 33L38 38L44 34",gold,2.4) +
        shape("M3 29L6 18Q15 10 32 10L42 19L44 29L31 24L17 33Z",gold) +
        path("M6 26L9 19Q22 10 31 13L40 19L41 25L31 20L16 30Z",enamel) +
        shape("M11 23L3 5L19 18ZM21 16L24 2L32 14ZM34 16L44 8L40 21Z",silver) +
        gem(19,23,12,14) + sparkle(15,18,.73);
      break;
    default:
      art = gem(24,24,32,40);
  }
  const defs = ramp("b",[tint,ink,"#160f2e","#050911"],true) +
    ramp("g",["#fff8b2","#ffcb62","#a75528","#ffea92","#bd662e"]) +
    ramp("s",["#ffffff","#afdbf9","#506399","#acc8f3","#4a4f77"]) +
    ramp("e",[ice,glow,tint,ink]) + ramp("j",[ice,glow,tint,ink,shadow],true);
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="100%" height="100%" aria-hidden="true" stroke-linecap="round" stroke-linejoin="round">' +
    '<defs>'+defs+'</defs><rect width="48" height="48" fill="'+url("b")+'"/>' +
    '<g opacity=".24">' + path("M2 3L24 18L15 0L25 18L44 0L29 21L48 15L25 29L47 43L24 34L6 48L15 28L0 37L11 24L0 22L15 20Z",glow) + '</g>' +
    dot(8,13,1,glow) + dot(42,28,.75,ice) + sparkle(8,10,.4) + sparkle(40,37,.4) +
    art + '</svg>';
}
