import os,shutil,subprocess,sys
S=os.path.dirname(os.path.abspath(__file__)); src=sys.argv[1]; out=open(S+'/ergebnis.txt','w')
M=[("unveraendert",None,None,None),
("tail_f ohne +1","schaetzfehler.R","(d - st) / (et - st + 1)","(d - st) / (et - st)"),
("psi ohne m/(m-1)","schaetzfehler.R"," * sqrt(m / pmax(1, m - 1))",""),
("W ohne kuenftigen Teil","schaetzfehler.R",") + w * be",") + 0 * be"),
("W ohne bisher","schaetzfehler.R","(spaet$bisher[match(offen$Claim_id, spaet$Claim_id)])","0"),
("Mack kov halbiert","bausteine.R","kov <- kov + 2 *","kov <- kov + 1 *"),
("index_modell se_mu ohne 1/(1-phi)","bausteine.R","/ n) / (1 - phi), letzte","/ n), letzte"),
("index_modell n-3 -> n-1","bausteine.R","(n - 3)","(n - 1)"),
("rentenwerte Varianz 0","schaetzfehler.R","v = pmax(0, rowSums((C^2 - vorher^2) * S) - e^2)","v = 0 * e"),
("rentenwerte Mittel S verschoben","schaetzfehler.R","S <- 1 - probs; e","S <- cbind(1, 1 - probs[, -ncol(probs)]); e"),
("Poisson -> feste Zahl","schaetzfehler.R","sum(anzahl * ((b + f * be[i])^2 + f^2 * va[i]))","sum(anzahl * (f^2 * va[i]))"),
("indexiert ignoriert","reserverisiko.R","1 + indexiert * (G - 1)","1 + (G - 1)"),
("Schaetzfehler im Simulationsweg weg","reserverisiko.R","* ln(schaetz_vk)","* 1"),
("spaet runden","schaetzfehler.R","N[i, j] <- round(x)","N[i, j] <- ceiling(x)"),
("bisher ohne Umindizierung","schaetzfehler.R","sum(h * tf[as.character(y + x)] / tf[as.character(y)])","sum(h)"),
("f = 1","schaetzfehler.R","f <- tf[as.character(stichtag + 1 + s)] / w1","f <- 0 * s + 1"),
("Zahlungsstrom ohne Index","schaetzfehler.R","* tf) * G[t], 0)","* tf), 0)"),
("Rente ohne Index J","schaetzfehler.R","b <- J[t] * tf","b <- tf"),
("Rentenanteil Zahlungsstrom","sicr_anbindung.R","e$zahlungen * (1 + e$be_spaet / e$be)","e$zahlungen"),
]
for name,f,a,b in M:
    d=S+'/w'; shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
    for x in ('R','tests','README.md'): (shutil.copytree if os.path.isdir(src+'/'+x) else shutil.copy)(src+'/'+x,d+'/'+x)
    if f:
        hits=[d+'/R/'+x for x in os.listdir(d+'/R') if a in open(d+'/R/'+x).read()]
        p=hits[0] if len(hits)==1 else None; t=open(p).read() if p else ''
        if not p: out.write(f"{name}: NICHT EINDEUTIG GEFUNDEN {len(hits)}\n"); out.flush(); continue
        open(p,'w').write(t.replace(a,b))
    r=subprocess.run(['nice','Rscript','tests/test_reserverisiko.R'],cwd=d,env=dict(os.environ,SICR_TEST='pflicht'),capture_output=True,text=True)
    out.write(f"{name}: rc={r.returncode} {'' if r.returncode==0 else r.stderr.strip().splitlines()[0][:150]}\n"); out.flush()
out.write("fertig\n")
