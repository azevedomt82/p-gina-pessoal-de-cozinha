/* Escreve receitas.js sempre no mesmo formato.
   Usado pelo Modo dono (editar receitas no site) e para arrumar o ficheiro à mão:
   node serializa.js   → reescreve receitas.js neste formato */
(function(g){
  const S = JSON.stringify;
  const obj = (o, sep) => "{" + Object.keys(o).filter(k => o[k] !== undefined).map(k => k + ":" + S(o[k])).join(sep) + "}";
  const TOPO = ["id","titulo","cozinha","tipo","resumo","doses","tempo","origem","vinho"];
  const LISTAS = ["ingredientes","passos","porque","notas"];
  function receita(r){
    const c = [];
    TOPO.concat(Object.keys(r).filter(k => !TOPO.includes(k) && !LISTAS.includes(k))).forEach(k => { if (r[k] !== undefined) c.push("  " + k + ": " + S(r[k])); });
    if (r.ingredientes) c.push("  ingredientes: [\n" + r.ingredientes.map(i => "    " + obj(i, ",")).join(",\n") + "\n  ]");
    if (r.passos) c.push("  passos: [\n" + r.passos.map(p => "    " + obj(p, ", ")).join(",\n") + "\n  ]");
    ["porque","notas"].forEach(k => { if (r[k] && r[k].length) c.push("  " + k + ": [\n" + r[k].map(x => "    " + S(x)).join(",\n") + "\n  ]"); });
    return "{\n" + c.join(",\n") + "\n}";
  }
  g.serializaReceitas = (cabecalho, lista) => cabecalho + "window.RECEITAS = [\n" + lista.map(receita).join(",\n") + "\n];\n";

  if (typeof require !== "undefined" && typeof module !== "undefined" && require.main === module){
    const fs = require("fs"), p = require("path").join(__dirname, "receitas.js");
    const txt = fs.readFileSync(p, "utf8"), w = {};
    new Function("window", txt)(w);
    fs.writeFileSync(p, g.serializaReceitas(txt.slice(0, txt.indexOf("window.RECEITAS")), w.RECEITAS));
    console.log("receitas.js arrumado: " + w.RECEITAS.length + " receitas");
  }
})(typeof window !== "undefined" ? window : globalThis);
