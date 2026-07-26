/* Deliberately unremarkable: the point is that it compiles under the full
   warning set with warnings-as-errors on, not that it does anything. */
#include <vector>

int main()
{
    std::vector<int> values{1, 2, 3};

    int sum = 0;
    for(int const value: values)
    {
        sum += value;
    }

    return sum == 6 ? 0 : 1;
}
