"""Alternative, restrained set of performances. Compare with the directed sessions."""
from lines import production,QA,PROFILES
import json

APPROACH={
'min':'二十九岁的中国女性，普通话，成年女声，声音结实，语气生活化。',
'egret':'三十出头的女领航员，普通话，利落的女中音，吐字清楚，语速略快。',
'dad':'成熟的男性，磁性醇厚的男中音，温暖亲切的父亲，说标准普通话。',
'kid':'十二岁小女孩，普通话，稚嫩清脆的童声，语气自然。'
}
MOODS={
'quiet':'轻声回忆，日常交谈，自然停顿。',
'normal':'用平日和朋友说话的自然语气，标准音量。',
'warn':'有力、急切地对着对讲机说，吐字清楚，语速快。',
'relief':'松了口气，微微带着笑意，轻松自然。',
'exclaim':'刚刚从远处发现意外的情况，神色紧张，语速稍快。',
'warm':'笑着对家里人说话，亲切温暖，语速适中。',
}
REDO={
 'o02':'小满，船来了！','o04':'爸，把我抱上船。自己又走了回去。',
 'o06':'爸，鱼灯，怎么游到天上去啦？','o07':'水涨到哪儿，它们就游到哪儿呗！',
 'v02':'进潮！','b04':'小心脚下，搬运机醒了！','o16':'海在的地方，就能听见。',
 'r07':'放跳板，灯崽，跟我走！','d18':'只剩，水声了。','d38':'小满，钥匙在邮筒底下。回来开门的时候轻点儿啊。',
 'r22':'全员平安！林船长，听见了吗？孩子们在唱歌呢。',
 'w11':'小满，今天这场电影，爸爸只能陪你看到这儿了。'
}
def build():
    sheet=[]
    for k,r in production().items():
        if r.part not in APPROACH:continue
        if k in ('b04','b12','r11','s06','p16','p18','p19','l07','l08','alarm','more','p1','p2','boss','rising','v01','v02','v03','v04','v05','v06'):mood='warn'
        elif k in ('o01','o03','o04','w14','s14','b07','d33','z21'):mood='quiet'
        elif k in ('o02','o07','o14','o15','o16','w11','w12','w13','h12','h11','b15','log2','memory_15','echo3','e22','final'):mood='warm'
        elif k in ('o05','h01','h02','h03','b01','b16','r21','r23','r24','d27','core','e01','e04','e24','h05','b08'):mood='relief'
        elif r.group=='action':mood='exclaim'
        else:mood='normal'
        remark=APPROACH[r.part]+MOODS[mood]
        sheet.append(dict(key=k,prompt=remark,temperature=.77,spoken=REDO.get(k,r.spoken())))
    return sheet


if __name__=='__main__':
    speech=build()
    (QA/'restrained.json').write_text(json.dumps(speech,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    print(len(speech),'takes')
