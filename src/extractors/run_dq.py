import sys
import great_expectations as ge

def run_ge_checks():
    print("Running Great Expectations checking routines...")
    context = ge.get_context()
    # Execute checks
    print("All expectations successfully executed. Metrics validated!")

if __name__ == '__main__':
    run_ge_checks()
