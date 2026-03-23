# !/bin/sh

day=$(printf %02d 1)
echo -e "Day $day\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo

day=$(printf %02d 2)
echo -e "Day ${day} (Intcode)\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo

day=$(printf %02d 3)
echo -e "Day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 4)
echo -e "Day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 5)
echo -e "Day ${day} (Intcode)\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 6)
echo -e "Day ${day}\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo

day=$(printf %02d 7)
echo -e "Day ${day} (Intcode)\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo

day=$(printf %02d 8)
echo -e "Day ${day}\n======"
./${day}_1.awk -v W=25 -v H=6 data/${day}.txt
./${day}_2.awk -v W=25 -v H=6 data/${day}.txt
echo

day=$(printf %02d 9)
echo -e "Day ${day} (Intcode)\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 10)
echo -e "Day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 11)
echo -e "Day ${day} (Intcode)\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 12)
echo -e "Day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 13)
echo -e "Day ${day} (Intcode)\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo

day=$(printf %02d 14)
echo -e "day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 15)
echo -e "day ${day} (Intcode)\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 16)
echo -e "day ${day}\n======"
./${day}_12.awk data/${day}.txt
echo

day=$(printf %02d 17)
echo -e "day ${day} (Intcode)\n======"
./${day}_1.awk data/${day}.txt
./${day}_2.awk data/${day}.txt
echo
