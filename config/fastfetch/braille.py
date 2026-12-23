import sys, subprocess
src, W, H = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
pw, ph = W*2, H*4
def load(extra):
    raw = subprocess.run(['magick', src, '-colorspace','gray', '-resize', f'{pw}x{ph}!', *extra, '-depth','8','gray:-'], capture_output=True).stdout
    return [[raw[y*pw+x] for x in range(pw)] for y in range(ph)]
fill = load([])
edge = load(['-threshold','50%','-morphology','EdgeIn','Diamond:1'])
bits = [(0,0,0x01),(0,1,0x02),(0,2,0x04),(1,0,0x08),(1,1,0x10),(1,2,0x20),(0,3,0x40),(1,3,0x80)]
out=[]
for cy in range(H):
    line=''
    for cx in range(W):
        v=0
        for dx,dy,b in bits:
            x,y=cx*2+dx, cy*4+dy
            on = edge[y][x]>100 or (fill[y][x]>127 and (x+y)%2==0)
            if on: v|=b
        line+=chr(0x2800+v)
    out.append(line.rstrip('⠀') or '⠀')
print('\n'.join(out))
