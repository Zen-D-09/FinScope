from concurrent.futures import ThreadPoolExecutor
import subprocess, json, os

codes = "300750 002594 300014 002074 002460 002466 002709 300073 600438 601012 300274 601877 002129 600089 002202 601615 300443 300450 002850 603799 603806 600884 300316 002340".split()


def get(code):
    c = ("sh" if code[0] == "6" else "sz") + code
    urls = [
        "https://emweb.securities.eastmoney.com/PC_HSF10/NewFinanceAnalysis/ZYZBAjaxNew?code="
        + c.upper()
        + "&type=1",
        "https://web.ifzq.gtimg.cn/appstock/app/fqkline/get?param="
        + c
        + ",month,2019-01-01,2026-11-30,104,hfq",
    ]
    for i, u in enumerate(urls):
        fn = "data/" + code + str(i) + ".json"
        if not os.path.exists(fn):
            subprocess.run(
                ["curl", "-fsSL", "--retry", "2", "--max-time", "14", u, "-o", fn]
            )
    try:
        f, p = [
            json.load(open("data/" + code + str(i) + ".json"))["data"] for i in range(2)
        ]
        px = p[c]["hfqmonth"]
        print(
            code,
            f[0]["SECURITY_NAME_ABBR"],
            len(f),
            len(px),
            px[-1][0],
            f[0]["REPORT_DATE"][:4],
            [
                (a["REPORT_DATE"][:4], k)
                for a in f[:8]
                for k in ["ROEJQ", "ZCFZL", "JYXJLYYSR", "NOTICE_DATE"]
                if a[k] == None
            ],
        )
    except Exception as e:
        print(code, e)


if __name__ == "__main__":
    os.makedirs("data", exist_ok=True)
    with ThreadPoolExecutor(5) as ex:
        list(ex.map(get, codes))
