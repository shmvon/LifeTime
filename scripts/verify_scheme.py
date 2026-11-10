#!/usr/bin/env python3
import sys

def verify_stats(lifetime_file):
    with open(lifetime_file, 'r') as f:
        lines = f.readlines()

    # Track 7 days x 24 hours
    days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
    day_hours = {d: ['FREE'] * 24 for d in days}
    
    for raw in lines:
        line = raw.strip()
        if not line or line.startswith('#') or line.startswith('@'):
            continue
        parts = line.split()
        if len(parts) < 3:
            continue
        days_token, time_token, act = parts[0], parts[1], parts[2]
        
        # parse days
        target_days = []
        if '-' in days_token:
            d1, d2 = days_token.split('-')
            i1, i2 = days.index(d1), days.index(d2)
            target_days = days[i1:i2+1]
        elif ',' in days_token:
            target_days = days_token.split(',')
        else:
            target_days = [days_token]
            
        t1, t2 = time_token.split('-')
        h1 = int(t1.split(':')[0])
        h2 = int(t2.split(':')[0])
        
        for d in target_days:
            for h in range(h1, h2):
                day_hours[d][h] = act

    totals = {}
    for d in days:
        for h in range(24):
            act = day_hours[d][h]
            totals[act] = totals.get(act, 0) + 1

    print("Weekly Hours per Activity:")
    for act, h in sorted(totals.items(), key=lambda x: -x[1]):
        print(f"  {act:<10}: {h:3d} h/wk ({h/7.0:4.2f} h/day, {h/168.0*100:4.1f}%)")
        
    expected = {
        'SLEEP': 56,
        'ROUTINE': 32,
        'WORK': 40,
        'LEISURE': 22,
        'COMMUTE': 10,
        'EXERCISE': 8
    }
    mismatch = False
    for k, v in expected.items():
        if totals.get(k, 0) != v:
            print(f"MISMATCH in {k}: expected {v}, got {totals.get(k, 0)}")
            mismatch = True
    if not mismatch and sum(totals.values()) == 168:
        print("\nAll stats match daily structure.xlsx totals exactly (168h total).")

if __name__ == '__main__':
    verify_stats('schemes/standard-week.lifetime')

