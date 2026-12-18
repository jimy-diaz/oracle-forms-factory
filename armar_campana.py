import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings

SOL = {"A": 11622156, "B": 12313540, "C": 12402741, "D": 10629222, "E": 11913919, "F": 11821175}
s = connection_settings()
assert s["host"] == "10.1.2.76"
with connect(s) as c:
    cur = c.cursor()
    for letter, sol in SOL.items():
        cur.execute("select sna_nmro_snstro, sna_dscrpcion_estdo, sna_estdo_snstro, sna_estdo_pgo, sna_vlor_avsdo from avsos_snstros where sna_nmro_item = :s", s=sol)
        aviso = cur.fetchall()
        print(letter, sol, "aviso", aviso)
        for row in aviso:
            n = row[0]
            cur.execute("""select m.mre_estdo_rsrva, m.mre_vlor_rsrva, m.mre_vlor_lbrdo, d.dmr_tpo_oper, d.dmr_val_cont_rsrva, d.dmr_val_cont_lbrcion
                             from mvntos_rsrva m left join dtlle_mvntos_rsrva d on d.dmr_cod_rsrva = m.mre_cdgo_rsrva
                            where m.mre_nmro_snstro = :n and m.mre_nmro_item = :s order by d.dmr_cod_dlleres""", n=n, s=sol)
            print("   reserva:", cur.fetchall())
            cur.execute("select lqt_estdo_lqdcion, count(*) from lqdcnes_dtlle where lqt_nmro_snstro = :n and lqt_nmro_slctud = :s group by lqt_estdo_lqdcion", n=n, s=sol)
            print("   liquidacion detalle por estado:", cur.fetchall())
    c.rollback()
