name="hamza"
age=25
echo "$name"
echo "$age"

echo 'hello $name'
echo "hello $name"
echo $(date)

today=$(date +%Y-%m-%d)
echo "today is $today"
file_count=$(ls | wc -l)
echo "There are $file_count files" 



