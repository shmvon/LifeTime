#!/usr/bin/env python3
"""
Convert daily structure.xlsx into standard-week.lifetime.
Uses standard library zipfile/xml parsing to remain dependency-free.
"""

import sys
import os
import zipfile
import re
from xml.etree import ElementTree as ET

def parse_xlsx(xlsx_path):
    with zipfile.ZipFile(xlsx_path, 'r') as z:
        # Load shared strings
        shared_strings = []
        if 'xl/sharedStrings.xml' in z.namelist():
            tree = ET.fromstring(z.read('xl/sharedStrings.xml'))
            for si in tree.findall('{http://schemas.openxmlformats.org/spreadsheetml/2006/main}si'):
                text_elems = si.findall('.//{http://schemas.openxmlformats.org/spreadsheetml/2006/main}t')
                shared_strings.append(''.join(t.text or '' for t in text_elems))

        # Parse sheet1
        sheet_xml = z.read('xl/worksheets/sheet1.xml')
        sheet = ET.fromstring(sheet_xml)
        ns = {'ns': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}
        
        # Grid: row 3-26 (hours 0-23), cols C-I (Mon-Sun)
        # Map: Col -> Day index (0=MON..6=SUN)
        col_to_day = {'C': 0, 'D': 1, 'E': 2, 'F': 3, 'G': 4, 'H': 5, 'I': 6}
        days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']
        
        # 7 days x 24 hours matrix
        grid = {d: [''] * 24 for d in days}
        
        for row in sheet.findall('.//ns:row', ns):
            r_idx = row.get('r')
            if not r_idx:
                continue
            r_num = int(r_idx)
            # rows 3 to 26 represent hours 0 to 23
            if 3 <= r_num <= 26:
                hour = r_num - 3
                for c in row.findall('ns:c', ns):
                    ref = c.get('r', '')
                    col_letter = re.match(r'([A-Z]+)', ref).group(1)
                    if col_letter in col_to_day:
                        day_name = days[col_to_day[col_letter]]
                        t = c.get('t')
                        v_elem = c.find('ns:v', ns)
                        if v_elem is not None and v_elem.text:
                            val = v_elem.text
                            if t == 's':
                                val = shared_strings[int(val)]
                            # Fix EXCERCISE spelling
                            if val.strip() == 'EXCERCISE':
                                val = 'EXERCISE'
                            grid[day_name][hour] = val.strip()
    return days, grid

def consolidate_schedule(days, grid):
    # Consolidate each day's consecutive hourly slots into blocks: (start_h, end_h, activity)
    day_blocks = {}
    for d in days:
        blocks = []
        cur_act = None
        start_h = 0
        for h in range(24):
            act = grid[d][h]
            if act != cur_act:
                if cur_act is not None:
                    blocks.append((start_h, h, cur_act))
                cur_act = act
                start_h = h
        if cur_act is not None:
            blocks.append((start_h, 24, cur_act))
        day_blocks[d] = blocks

    # Group days with identical blocks
    # e.g. Mon-Fri identical?
    lines = []
    # Find unique day patterns
    day_patterns = {}
    for d in days:
        pattern = tuple(day_blocks[d])
        day_patterns.setdefault(pattern, []).append(d)
        
    for pattern, d_list in day_patterns.items():
        if d_list == ['MON', 'TUE', 'WED', 'THU', 'FRI']:
            day_str = 'MON-FRI'
        elif d_list == ['SAT', 'SUN']:
            day_str = 'SAT-SUN'
        elif d_list == days:
            day_str = 'MON-SUN'
        else:
            day_str = ','.join(d_list)
            
        for start_h, end_h, act in pattern:
            start_str = f"{start_h:02d}:00"
            end_str = "24:00" if end_h == 24 else f"{end_h:02d}:00"
            lines.append(f"{day_str:<12} {start_str}-{end_str}  {act}")
    return lines

def main():
    input_file = 'daily structure.xlsx'
    output_file = 'schemes/standard-week.lifetime'
    
    if len(sys.argv) > 1:
        input_file = sys.argv[1]
    if len(sys.argv) > 2:
        output_file = sys.argv[2]
        
    days, grid = parse_xlsx(input_file)
    blocks_lines = consolidate_schedule(days, grid)
    
    content = [
        "# Scheme: Standard Week",
        "# Generated from daily structure.xlsx",
        "",
        "# Activities: @activity <NAME> <SF_SYMBOL> <HEX_COLOR>",
        "@activity SLEEP    bed.double.fill       #5B6C8F",
        "@activity ROUTINE  checklist             #A0A0A0",
        "@activity COMMUTE  car.fill              #D9B26F",
        "@activity WORK     briefcase.fill        #4C8BF5",
        "@activity EXERCISE figure.run            #5CB85C",
        "@activity LEISURE  cup.and.saucer.fill   #F0AD4E",
        "",
        "# Schedule entries: <DAYS> <START>-<END> <ACTIVITY>"
    ]
    content.extend(blocks_lines)
    content.append("")
    
    os.makedirs(os.path.dirname(os.path.abspath(output_file)), exist_ok=True)
    with open(output_file, 'w') as f:
        f.write('\n'.join(content))
        
    print(f"Generated {output_file} successfully.")

if __name__ == '__main__':
    main()

